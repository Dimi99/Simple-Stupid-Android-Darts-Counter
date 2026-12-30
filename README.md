# Dart Score Counter

An offline Flutter darts scorer for Android. Add one or more uniquely named
players, arrange their order, and play 301, 501 or 701 with
straight-out or double-out checkout. The app follows the system light or dark
appearance. Choose a match of first to one through
five legs; the first player to reach the target wins. The player starting each
new leg rotates through the playing order.
On the scoreboard, filled squares show legs won and outlined squares show
the remaining legs needed to win. At the end of the match, the winner screen
shows the winner's match-wide three-dart average and returns to setup on Continue.

Enter a three-dart total with the on-screen number pad. Use the plus key to add
scores or subtotals before saving, for example `18 + 30`. The resulting total
is validated like any other turn. Alternatively, record each dart by segment
and multiplier. Use 25
for the bull (single 25 or double 25) and single 0 for a miss. A visit ends
early on a bust or checkout. Total-score entry asks whether the last dart was a
double when a double-out checkout is possible. Busts restore the score at the
start of the visit, and the undo button reverses the last turn.

The current player's match-wide three-dart average is points scored divided by darts
thrown, multiplied by three. Busts contribute zero points and count the darts
thrown. Every total-score entry counts as three darts, including early busts
and checkouts; dart-by-dart entries count the actual number entered. Undo also
restores leg results, starting order and averages across leg boundaries.

Games are held in memory and are lost when leaving the game or closing the app.
No network connection is needed to play. On Android, the screen stays on while
the app is visible; the normal screen timeout applies when it is backgrounded.

Run with `flutter run`, test with `flutter test`, or build an Android APK with
`flutter build apk`.

Android builds require a local `android/key.properties` file containing
`storeFile`, `storePassword`, `keyAlias`, and `keyPassword` for the release
upload keystore. Keep the keystore and its passwords private and backed up;
do not commit them. Build a signed Play Store bundle with
`flutter build appbundle --release`.

The Android privacy policy is in [web/privacy-policy.html](web/privacy-policy.html).
Host it at a publicly accessible, non-editable URL and provide that URL in the
app store listing. Review the policy and the store's data-safety disclosures
before release and whenever the app's data practices change.
