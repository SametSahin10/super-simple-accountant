# RevenueCat Paywall V2 & App Store Connect Checklist (Card #7)

> Note: During automated execution, the RevenueCat MCP connection returned `oauth2: "invalid_grant"`, so no live RevenueCat mutations were performed. Complete the manual steps below after reconnecting the RevenueCat plugin in Settings.

## 1. Reconnect RevenueCat & Verify Project `projc3d0feb1`
- Reconnect the RevenueCat account in the Plugins Manager.
- Confirm **Super Simple Accountant** (`projc3d0feb1`) has:
  - iOS app (`app.simpleaccountant.ios`, App Store ID `6740149654`)
  - Entitlement `plus` mapped to both `ssa_149_1m_1w0` (Monthly) and `ssa_1499_1y_1w0` (Annual)
  - Current offering `plus_monthly_and_annual` marked `is_current = true`

## 2. Connect App Store Connect API Key in RevenueCat
- In App Store Connect -> **Users and Access -> Integrations -> In-App Purchase / App Store Connect API**, generate/download the `.p8` key, Key ID, and Issuer ID.
- Upload them to RevenueCat -> **Project Settings -> Apps -> Super Simple Accountant (iOS)** (`app_store_connect_api_key_configured`).
- Also store `REVENUECAT_SECRET_API_KEY` in Firebase Secret Manager for server-side verification in `functions/src/ai_quota.ts`.

## 3. Fix Missing 7-Day Free Trial & Update Pricing on App Store Connect
- **Annual SKU (`ssa_1499_1y_1w0`)**:
  - Add a **7-day Free Trial** introductory offer across all territories (currently missing on store).
  - Raise base price from `$14.99/yr` to **`$24.99/yr`** (recommended) or **`$29.99/yr`**.
- **Monthly SKU (`ssa_149_1m_1w0`)**:
  - Confirm **7-day Free Trial** introductory offer is active.
  - Raise base price from `$1.49/mo` to **`$3.99/mo`** (recommended) or **`$4.99/mo`**.

## 4. Configure & Publish Paywall V2 in RevenueCat Dashboard
- Attach a **Paywalls V2** template to offering `plus_monthly_and_annual` matching the **Emerald Ledger** brand:
  - **Headline**: `Track Every Dollar in Seconds`
  - **Subheadline**: `Speak naturally or snap receipts with unlimited AI.`
  - **Accent Color**: `#0F8B6D` (Light) / `#18B88F` (Dark)
  - **Value Bullets**:
    1. Unlimited Voice-to-Entry AI in any language
    2. Unlimited AI Receipt Scanner with auto-categorization
    3. Multi-device Cloud Sync + PDF & CSV export
  - **Package Selector**: Pre-select **Annual (Save 48%)** with `7-Day Free Trial` badge; Monthly secondary.
  - **Footer**: Restore Purchases, Terms of Service, Privacy Policy (`https://simpleaccountant.app`).
