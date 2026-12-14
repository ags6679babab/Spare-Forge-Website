const cors = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type, x-supabase-api-version",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
  "Access-Control-Max-Age": "86400"
};

const reply = (body: unknown, status = 200) =>
  new Response(JSON.stringify(body), {
    status,
    headers: { ...cors, "Content-Type": "application/json", "Cache-Control": "no-store" }
  });

async function request(url: string, key: string, init: RequestInit = {}) {
  const controller = new AbortController();
  const timer = setTimeout(() => controller.abort(), 12000);
  try {
    return await fetch(url, {
      ...init,
      signal: controller.signal,
      headers: {
        apikey: key,
        Authorization: `Bearer ${key}`,
        "Content-Type": "application/json",
        ...(init.headers || {})
      }
    });
  } finally {
    clearTimeout(timer);
  }
}

Deno.serve(async (req: Request) => {
  // Return browser preflight before reading secrets or contacting any service.
  if (req.method === "OPTIONS") return new Response(null, { status: 204, headers: cors });
  if (req.method !== "POST") return reply({ error: "Method not allowed" }, 405);

  try {
    const base = Deno.env.get("SUPABASE_URL");
    const serviceKey = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY");
    if (!base || !serviceKey) return reply({ error: "Order service is not configured." }, 503);

    const body = await req.json();
    const name = String(body.customer_name || "").trim();
    const email = String(body.customer_email || "").trim();
    const country = String(body.country || "").trim();
    const items = Array.isArray(body.items) ? body.items : [];

    if (name.length < 2 || !/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email) ||
        !country || items.length < 1 || items.length > 20) {
      return reply({ error: "Enter valid customer details and between 1 and 20 cart items." }, 400);
    }

    const ids = [...new Set(items.map((x: any) => String(x.product_id || "")))];
    if (ids.some((id: string) => !/^[1-9][0-9]*$/.test(id))) {
      return reply({ error: "Invalid product in cart." }, 400);
    }

    const productQuery = new URLSearchParams({
      select: "id,name,part_number,offer_price,was_price,cost_price,active",
      id: `in.(${ids.join(",")})`,
      active: "eq.true"
    });
    const productResponse = await request(`${base}/rest/v1/products?${productQuery}`, serviceKey);
    if (!productResponse.ok) throw new Error(`Could not verify cart items (database ${productResponse.status}).`);
    const products = await productResponse.json();
    if (!Array.isArray(products) || products.length !== ids.length) {
      return reply({ error: "One or more parts are no longer available. Refresh your cart." }, 409);
    }

    const byId = new Map(products.map((p: any) => [String(p.id), p]));
    let subtotal = 0;
    let discount = 0;
    const lines: any[] = [];

    for (const item of items) {
      const p: any = byId.get(String(item.product_id));
      const qty = Number(item.quantity);
      if (!p || !Number.isInteger(qty) || qty < 1 || qty > 99) {
        return reply({ error: "Invalid quantity or product." }, 400);
      }
      const unit = Number(p.offer_price);
      if (!Number.isFinite(unit) || unit <= 0) {
        return reply({ error: "A cart item does not have a confirmed selling price." }, 400);
      }
      const original = Math.max(unit, Number(p.was_price || unit));
      subtotal += Math.round(original * qty * 100) / 100;
      discount += Math.round((original - unit) * qty * 100) / 100;
      lines.push({
        product_id: p.id,
        product_name: p.name,
        part_number: p.part_number,
        quantity: qty,
        unit_price_kes: unit,
        unit_cost_kes: p.cost_price,
        line_total_kes: Math.round(unit * qty * 100) / 100
      });
    }

    subtotal = Math.round(subtotal * 100) / 100;
    discount = Math.round(discount * 100) / 100;
    const displayCurrency = String(body.display_currency || "KES").toUpperCase();
    const allowed = ["KES", "USD", "EUR", "GBP", "JPY", "AED", "CAD", "ZAR", "TZS", "UGX"];
    const orderCurrency = allowed.includes(displayCurrency) ? displayCurrency : "KES";
    let rateToKes = 1;
    let rateSource = "KES base";

    if (orderCurrency !== "KES") {
      const fxController = new AbortController();
      const fxTimer = setTimeout(() => fxController.abort(), 5000);
      try {
        const fxResponse = await fetch("https://open.er-api.com/v6/latest/KES", { signal: fxController.signal });
        const fx = await fxResponse.json();
        const foreignPerKes = Number(fx?.rates?.[orderCurrency]);
        if (!fxResponse.ok || fx?.result !== "success" || !(foreignPerKes > 0)) {
          return reply({ error: "Exchange-rate service is unavailable. Please submit in KES or try again." }, 503);
        }
        rateToKes = 1 / foreignPerKes;
        rateSource = "open.er-api.com";
      } finally {
        clearTimeout(fxTimer);
      }
    }

    const orderNumber = "SF-" + new Date().toISOString().slice(0, 10).replaceAll("-", "") +
      "-" + crypto.randomUUID().slice(0, 6).toUpperCase();

    const orderPayload = {
      order_number: orderNumber,
      customer_name: name,
      customer_email: email,
      customer_phone: String(body.customer_phone || "").slice(0, 40),
      country,
      city: String(body.city || "").slice(0, 100),
      address: String(body.address || "").slice(0, 500),
      display_currency: orderCurrency,
      exchange_rate_to_kes: rateToKes,
      subtotal_kes: subtotal,
      discount_kes: discount,
      shipping_kes: null,
      total_kes: null,
      status: "awaiting_shipping_quote",
      payment_status: "unpaid",
      notes: String(body.notes || "").slice(0, 1000)
    };

    const orderResponse = await request(`${base}/rest/v1/orders?select=id,order_number`, serviceKey, {
      method: "POST",
      headers: { Prefer: "return=representation" },
      body: JSON.stringify(orderPayload)
    });
    const orderRows = await orderResponse.json();
    if (!orderResponse.ok || !Array.isArray(orderRows) || !orderRows[0]?.id) {
      throw new Error(`Could not save order (database ${orderResponse.status}).`);
    }
    const order = orderRows[0];

    // Give the customer a high-entropy, unguessable link to check/pay this order.
    const tokenBytes = crypto.getRandomValues(new Uint8Array(32));
    const paymentToken = btoa(String.fromCharCode(...tokenBytes)).replace(/\\+/g, "-").replace(/\\//g, "_").replace(/=+$/g, "");
    const tokenDigest = await crypto.subtle.digest("SHA-256", new TextEncoder().encode(paymentToken));
    const tokenHash = Array.from(new Uint8Array(tokenDigest)).map(b => b.toString(16).padStart(2, "0")).join("");
    const accessResponse = await request(`${base}/rest/v1/order_payment_access`, serviceKey, {
      method: "POST",
      headers: { Prefer: "return=minimal" },
      body: JSON.stringify({ order_id: order.id, token_hash: tokenHash,
        expires_at: new Date(Date.now() + 1000 * 60 * 60 * 24 * 90).toISOString() })
    });
    if (!accessResponse.ok) {
      await request(`${base}/rest/v1/orders?id=eq.${encodeURIComponent(String(order.id))}`, serviceKey, {
        method: "DELETE", headers: { Prefer: "return=minimal" }
      });
      throw new Error("Secure order payment access could not be created. Apply the payment-access database migration first.");
    }

    if (orderCurrency !== "KES") {
      const fxSave = await request(`${base}/rest/v1/exchange_rates`, serviceKey, {
        method: "POST",
        headers: { Prefer: "return=minimal" },
        body: JSON.stringify({
          base_currency: orderCurrency,
          quote_currency: "KES",
          rate: rateToKes,
          source: rateSource
        })
      });
      if (!fxSave.ok) console.error("Exchange-rate snapshot could not be saved:", fxSave.status);
    }

    const itemResponse = await request(`${base}/rest/v1/order_items`, serviceKey, {
      method: "POST",
      headers: { Prefer: "return=minimal" },
      body: JSON.stringify(lines.map(line => ({ ...line, order_id: order.id })))
    });

    if (!itemResponse.ok) {
      await request(`${base}/rest/v1/orders?id=eq.${encodeURIComponent(String(order.id))}`, serviceKey, {
        method: "DELETE",
        headers: { Prefer: "return=minimal" }
      });
      throw new Error(`Could not save order items (database ${itemResponse.status}).`);
    }

    return reply({
      order_id: order.id,
      order_number: order.order_number,
      subtotal_kes: subtotal,
      discount_kes: discount,
      status: "awaiting_shipping_quote",
      payment_token: paymentToken
    });
  } catch (error) {
    console.error("create-order failed:", error);
    const message = error instanceof Error && error.name === "AbortError"
      ? "The database or exchange-rate service took too long. Please try again."
      : error instanceof Error ? error.message : "Unable to create order.";
    return reply({ error: message }, 500);
  }
});
