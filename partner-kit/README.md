# Vinster Partner sale tracking

When someone buys from you after tapping **Buy** in Vinster, your website tells
Vinster about the order automatically. Vinster's links carry a referral code
(`vinster_ref=VIN-…`); the code below remembers it when the buyer arrives and
sends it, with the order number and value, when the order completes.

Replace `YOUR_TRACKING_KEY` with the key Vinster gave you. Nothing about the
buyer is sent — only the referral code, your order number and the order value.

## Any website

**1. On every page** (in the site template, before `</body>`):

```html
<script>
(function () {
  var m = location.search.match(/[?&]vinster_ref=(VIN-[0-9A-Fa-f]{10})/);
  if (m) {
    try { localStorage.setItem('vinster_ref', JSON.stringify({ ref: m[1], at: Date.now() })); } catch (e) {}
    document.cookie = 'vinster_ref=' + m[1] + '; max-age=2592000; path=/; SameSite=Lax';
  }
  window.vinsterSale = function (order, value, currency) {
    var ref = null;
    try { var s = JSON.parse(localStorage.getItem('vinster_ref') || 'null'); if (s && Date.now() - s.at < 2592000000) ref = s.ref; } catch (e) {}
    if (!ref) { var c = document.cookie.match(/(?:^|; )vinster_ref=(VIN-[0-9A-Fa-f]{10})/); if (c) ref = c[1]; }
    if (!ref) return;
    var body = JSON.stringify({ key: 'YOUR_TRACKING_KEY', ref: ref, order: String(order), value: value, currency: currency || 'GBP' });
    var url = 'https://skwfykendnhnhhbdrfbr.supabase.co/functions/v1/partner-conversion';
    if (!(navigator.sendBeacon && navigator.sendBeacon(url, body))) fetch(url, { method: 'POST', body: body, keepalive: true });
  };
})();
</script>
```

**2. On the order confirmation page**, with your order number and the order
value (goods including VAT, excluding delivery):

```html
<script>vinsterSale('ORDER_NUMBER', ORDER_VALUE, 'GBP');</script>
```

## Shopify

Settings → Customer events → Add custom pixel → name it "Vinster", paste this,
set Permission to "Not required", save and Connect:

```js
const KEY = 'YOUR_TRACKING_KEY';
const URL = 'https://skwfykendnhnhhbdrfbr.supabase.co/functions/v1/partner-conversion';

analytics.subscribe('page_viewed', async (event) => {
  const m = (event.context.document.location.search || '').match(/[?&]vinster_ref=(VIN-[0-9A-Fa-f]{10})/);
  if (m) await browser.localStorage.setItem('vinster_ref', JSON.stringify({ ref: m[1], at: Date.now() }));
});

analytics.subscribe('checkout_completed', async (event) => {
  let saved = null;
  try { saved = JSON.parse((await browser.localStorage.getItem('vinster_ref')) || 'null'); } catch (e) {}
  if (!saved || Date.now() - saved.at > 30 * 864e5) return;
  const checkout = event.data.checkout;
  fetch(URL, {
    method: 'POST',
    keepalive: true,
    body: JSON.stringify({
      key: KEY,
      ref: saved.ref,
      order: String(checkout.order?.id ?? checkout.token),
      value: checkout.subtotalPrice?.amount ?? checkout.totalPrice?.amount,
      currency: checkout.currencyCode || 'GBP',
    }),
  });
});
```

## From your own system

If your shop system can call a web address when an order completes:

```
POST https://skwfykendnhnhhbdrfbr.supabase.co/functions/v1/partner-conversion
{"key":"YOUR_TRACKING_KEY","ref":"VIN-…","order":"10234","value":250.00,"currency":"GBP"}
```

A sale counts when it arrives within 30 days of the buyer's tap in Vinster.
The same order number is only ever counted once.
