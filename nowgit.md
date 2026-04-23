# Git Repositories

## Main App Repository

| Property | Value |
|----------|-------|
| **App Name** | AquaPal |
| **Bundle ID** | com.zzoutuo.AquaPal |
| **Local Path** | /Volumes/ORICO-APFS/app/20260423/AquaPal |
| **Git Status** | ✅ Initialized, committed locally |
| **Remote** | ⏳ Not pushed yet |
| **Target Remote** | git@github.com:asunnyboy861/AquaPal.git |
| **Repo URL** | https://github.com/asunnyboy861/AquaPal (pending creation) |

### Push Instructions
```bash
# Load environment
set -a && source /Users/macmini4/.trae-cn/skills/ios-app-developer/.env && set +a

# Create repo and push
gh repo create asunnyboy861/AquaPal --public --source=. --remote=origin --push
```

---

## Policy Pages Repositories

**Monetization Model**: Subscription (IAP) - Requires 3 policy pages

| Repository | Purpose | Status | GitHub Pages URL |
|------------|---------|--------|------------------|
| AquaPal-privacy | Privacy Policy | ⏳ Pending | https://asunnyboy861.github.io/AquaPal-privacy/ |
| AquaPal-terms | Terms of Use | ⏳ Pending | https://asunnyboy861.github.io/AquaPal-terms/ |
| AquaPal-support | Support Page | ⏳ Pending | https://asunnyboy861.github.io/AquaPal-support/ |

### Policy Files Location
- **Privacy Policy**: `/Volumes/ORICO-APFS/app/20260423/AquaPal/docs/privacy.html`
- **Terms of Use**: `/Volumes/ORICO-APFS/app/20260423/AquaPal/docs/terms.html`
- **Support Page**: Not created yet (needs to be created)

### Deployment Instructions
```bash
# Load environment
set -a && source /Users/macmini4/.trae-cn/skills/ios-app-developer/.env && set +a

# 1. Create Privacy repo
gh repo create asunnyboy861/AquaPal-privacy --public
git clone git@github.com:asunnyboy861/AquaPal-privacy.git /tmp/AquaPal-privacy
cp /Volumes/ORICO-APFS/app/20260423/AquaPal/docs/privacy.html /tmp/AquaPal-privacy/index.html
cd /tmp/AquaPal-privacy && git add -A && git commit -m "Add privacy policy" && git push
gh api repos/asunnyboy861/AquaPal-privacy/pages -X POST -F source[branch]=main -F source[path]=/]

# 2. Create Terms repo
gh repo create asunnyboy861/AquaPal-terms --public
git clone git@github.com:asunnyboy861/AquaPal-terms.git /tmp/AquaPal-terms
cp /Volumes/ORICO-APFS/app/20260423/AquaPal/docs/terms.html /tmp/AquaPal-terms/index.html
cd /tmp/AquaPal-terms && git add -A && git commit -m "Add terms of use" && git push
gh api repos/asunnyboy861/AquaPal-terms/pages -X POST -F source[branch]=main -F source[path]=/]

# 3. Create Support repo (needs to be created first)
# Create support.html, then:
gh repo create asunnyboy861/AquaPal-support --public
git clone git@github.com:asunnyboy861/AquaPal-support.git /tmp/AquaPal-support
cp /path/to/support.html /tmp/AquaPal-support/index.html
cd /tmp/AquaPal-support && git add -A && git commit -m "Add support page" && git push
gh api repos/asunnyboy861/AquaPal-support/pages -X POST -F source[branch]=main -F source[path]=/]
```

---

## App Store Connect Links

| Resource | URL |
|----------|-----|
| **App Store Connect** | https://appstoreconnect.apple.com/apps |
| **App ID** | com.zzoutuo.AquaPal |
| **Team ID** | JP4TN5PTS3 |

---

## Related Documentation

| Document | Purpose | Status |
|----------|---------|--------|
| `us.md` | English operation guide | ✅ Created |
| `price.md` | Monetization configuration | ✅ Created |
| `capabilities.md` | Capabilities configuration | ✅ Created |
| `keytext.md` | App Store metadata | ✅ Created |
| `nowgit.md` | Git repository documentation | ✅ Created |

---

## Git Commit History

```
1abe42e Fix iPad blank screen issue by removing blocking semaphore
e6131dc Fix iCloud initialization crash when no iCloud account available
019887b Implement user-controlled iCloud sync with local storage default
a342e8e Update capabilities.md: All 4 capabilities configured successfully
cdc5601 Add capabilities configuration documentation
```

---

*Last updated: April 23, 2026*
