# Widget Extension Setup Guide

The widget files have been created but need to be added to Xcode as a separate target.

## Steps to Add Widget Extension:

### 1. Create Widget Extension Target (if not already exists)
1. In Xcode, click File → New → Target
2. Select "Widget Extension"
3. Name it: `SpendlystWidget`
4. Product Name: `SpendlystWidget`
5. **Uncheck** "Include Configuration Intent"
6. Click Finish
7. Activate the scheme when prompted

### 2. Add Widget Files to Target
The following files in `SpendlystWidget/` folder need to be in the widget target:
- `SpendlystWidget.swift`
- `SpendlystWidgetBundle.swift`
- `Info.plist`

### 3. Share Models with Widget
These files from the main app need to be added to BOTH targets (main app + widget):
- `Models/Transaction.swift`
- `Models/TransactionItem.swift`
- `Utils/Money.swift`

To share:
1. Select each file in Xcode
2. Open File Inspector (⌘⌥1)
3. Under "Target Membership", check BOTH:
   - ☑ Spendlyst
   - ☑ SpendlystWidget

### 4. Configure Widget Bundle Identifier
1. Select SpendlystWidget target
2. Go to Signing & Capabilities
3. Bundle Identifier should be: `YOUR_APP_ID.SpendlystWidget`
   (e.g., `com.yourcompany.spendlyst.SpendlystWidget`)

### 5. Configure App Groups (for data sharing) ⚠️ REQUIRED
Both Main App and Widget need the same App Group to share SwiftData:

**Main App:**
1. Select Spendlyst target
2. Signing & Capabilities → + Capability → App Groups
3. Add: `group.cagri.gider.business.Spendlyst`
4. ✅ Check the checkbox to enable it

**Widget:**
1. Select SpendlystWidget target
2. Signing & Capabilities → + Capability → App Groups
3. Add: `group.cagri.gider.business.Spendlyst` (same as above)
4. ✅ Check the checkbox to enable it

**Important:** Both app and widget must have the same App Group identifier. Without this, the widget cannot access the shared database and will show $0.00.

### 6. Build & Run
1. Select Spendlyst scheme
2. Build (⌘B)
3. Run on simulator or device
4. Add widget from home screen

## Note:
Widget extensions cannot be tested via command line build. They must be built and run through Xcode.

## Current Status:
- ✅ Widget source files created
- ❌ Widget target needs to be created in Xcode
- ❌ Files need to be added to widget target
- ❌ Models need to be shared between targets
- ❌ App Groups need to be configured


