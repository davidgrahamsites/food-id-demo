
# Food ID App - Quick Start Guide

I have already created the Xcode project for you.

## 1. Open the Project
1. Navigate to `FoodIdentifyApp` folder.
2. Double-click `FoodIdentifyApp.xcodeproj` to open it in Xcode.

## 2. Set Signing Team
1. Click the blue `FoodIdentifyApp` icon at the top of the Project Navigator (left sidebar).
2. Select the **FoodIdentifyApp** target.
3. Go to the **Signing & Capabilities** tab.
4. Under **Signing**, verify the **Bundle Identifier** (`com.agentic.foodid.FoodIdentifyApp`).
5. Select your **Team** from the dropdown menu (e.g., your Personal Team).
   - If you see "Status: Failed to register bundle identifier", try changing the Bundle Identifier to something unique.

## 3. Run on Device
1. Connect your iPhone via USB.
2. Select your iPhone in the device picker (top bar).
3. Press **Run (Play button)** or `Cmd + R`.
4. (First time only) Trust the developer in **Settings > General > VPN & Device Management** on your iPhone.

## 4. Usage
1. Tap the **Gear Icon** to enter your DashScope API Key.
2. Take a photo and tap **Identify Food**.
