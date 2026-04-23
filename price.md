# Price Configuration

## Monetization Model
Auto-renewable Subscription + One-time Purchase (IAP Required)

## Subscription Group
Group Name: AquaPal Pro

### Tier 0: Free (Always Available)
- **Type**: Free (limited features)
- **Features**: Basic water tracking, 3 drink types, basic buddy, daily goal
- **Purpose**: User acquisition, trial experience

### Tier 1: Monthly Subscription
- **Reference Name**: AquaPal Pro Monthly
- **Product ID**: com.zzoutuo.AquaPal.pro.monthly
- **Price**: $1.99 (USD)
- **Subscription Period**: 1 Month
- **Localization (English US)**:
  - Display Name: AquaPal Pro Monthly (max 35 chars)
  - Description: Unlock all premium features (max 55 chars)

### Tier 2: Yearly Subscription
- **Reference Name**: AquaPal Pro Yearly
- **Product ID**: com.zzoutuo.AquaPal.pro.yearly
- **Price**: $9.99 (USD)
- **Subscription Period**: 1 Year
- **Localization (English US)**:
  - Display Name: AquaPal Pro Yearly (max 35 chars)
  - Description: Save 58% with annual plan (max 55 chars)

### Tier 3: Lifetime (Non-consumable)
- **Reference Name**: AquaPal Pro Lifetime
- **Product ID**: com.zzoutuo.AquaPal.pro.lifetime
- **Price**: $24.99 (USD)
- **Type**: Non-consumable (One-time, no renewal)
- **Localization (English US)**:
  - Display Name: AquaPal Pro Lifetime (max 35 chars)
  - Description: One-time purchase, forever access (max 55 chars)

## Premium Features (Unlocked by any paid tier)
- All 12 drink types with hydration ratios
- Smart context-aware reminders
- Full buddy evolution system (5 stages)
- Buddy outfits and room customization
- Full history charts (weekly + monthly)
- Achievement badges and streaks
- Widget customization
- No ads, ever

## App Store Connect Setup Instructions
1. Go to App Store Connect → Your App → Subscriptions
2. Create Subscription Group: "AquaPal Pro"
3. Add subscriptions with above Product IDs
4. Configure localizations for each
5. Add Non-Consumable for Lifetime tier
6. Submit for review

## IAP Compliance Checklist (REQUIRED for Subscription Apps)
- [ ] Paywall displays subscription names
- [ ] Paywall displays subscription durations
- [ ] Dynamic pricing from StoreKit (no hardcoded prices)
- [ ] Renewal terms displayed
- [ ] Cancellation instructions displayed
- [ ] Free trial clause displayed
- [ ] Restore Purchases button implemented
- [ ] Privacy Policy link on paywall
- [ ] Terms of Use link on paywall
- [ ] NO dark patterns (no auto-selecting expensive options)
