# App Review notes for 1.1.4 (12)

Daywell is a self-directed Screen Time app for iPhone. No login, account, subscription or purchase is required. Please test on a physical iPhone with Screen Time available.

First launch in 1.1.4
1. Tap Set my rules. The two-app example is illustrative. Nothing is selected or blocked yet.
2. Tap Edit next to Shared daily limit. For a short test, enter 1 or 2 minutes and save. You can also add a daily block lasting at least 15 minutes.
3. Tap Continue to open Apple’s individual Screen Time authorization request. If already authorized, this step proceeds directly to the selection screen.
4. Tap Choose apps & websites. In Apple’s picker, expand a category and select a test app. Confirm in the system picker, review the rules, then tap Activate protection.
5. Use the selected app. When the shared limit is reached, iOS presents the shield. The system button closes the blocked app. Earlier activity today can count and iOS can delay callbacks and usage reports.

Existing selections open the dashboard directly. Tap Change to edit a selection or Edit to change a rule. Increasing or removing an active limit waits until the next reset. Other changes that relax protection also wait for any block spanning that reset. Upcoming changes shows the timing. A user can revoke access in Settings or uninstall Daywell.

The app uses Family Controls, Device Activity and Managed Settings. All five targets use Family Controls and a shared App Group. Exact usage is displayed by Apple’s report extension. The store screenshots use sample categories and usage.

Share problem is optional. It shows a form with device uptime and opens the iOS share sheet. Users choose a recipient or cancel. There is no automatic upload. The diagnostic attachment contains rule values, selection counts and recent events. It excludes selection tokens, app and website names, browsing history and exact usage measurements from the automatic logs. Text typed by the user is included.
