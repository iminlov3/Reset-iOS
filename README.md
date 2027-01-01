# Reset — iPhone habit tracker

A native SwiftUI iOS app for tracking multiple habits you want to stop. Data is stored locally on the device using UserDefaults; no account or network connection is required.

## Included
- Create and delete multiple habit trackers, each with a name and optional reason.
- Daily check-in: **Stayed clean** or **I slipped**. A day left untouched remains **Not logged**.
- Monthly history calendar with clean, slip, and unlogged states.
- Current streak and personal-best streak.
- Progress period selector, defaulting to **All Time**, with **7 Days**, **30 Days**, and **This Year** views.
- Clean-day count, slip count, and success rate for the selected period. Unlogged days are excluded from the success-rate calculation.
- Seven-day overview on each habit card.
- Dark, iPhone-friendly interface and local-only data.

## Build an IPA from Windows using GitHub Actions

You do **not** need a Mac locally. GitHub Actions will use a hosted macOS runner to compile the app and package an **unsigned IPA**. Sideloadly can sign the IPA with your Apple ID when installing it.

1. Sign in to [GitHub](https://github.com/) and create a **new private repository** (for example, `Reset-iOS`).
2. Extract this ZIP on your Windows PC.
3. Upload the **contents of the `Reset` folder** to the repository root. The root should contain `Reset.xcodeproj`, `Reset/`, `.github/`, and `README.md`. Make sure `.github/workflows/build-ipa.yml` is included.
4. Commit the files to the `main` branch.
5. Open the repository on GitHub and select **Actions**. If GitHub asks you to enable workflows, enable them.
6. Select **Build unsigned iOS IPA** in the left sidebar, then click **Run workflow** and confirm.
7. Wait for the run to finish with a green tick. Open that run and scroll to **Artifacts**.
8. Download **Reset-IPA**. Extract the downloaded artifact ZIP; it contains `Reset.ipa`.
9. Open Sideloadly on Windows, select `Reset.ipa`, connect your iPhone, enter your Apple ID as requested, and click **Start**.

The workflow also runs automatically whenever you push a commit to `main` or `master`. GitHub keeps the IPA artifact for 14 days; run the workflow again if it expires.

## Sideloading notes
- The workflow deliberately creates an **unsigned** IPA. Sideloadly applies the signing needed for installation.
- With a free Apple ID, apps typically need to be refreshed/re-signed every 7 days. Sideloadly's automatic refresh can help when configured and the device is reachable.
- Keep the same bundle identifier (`com.reset.habittracker`) between builds if you want to update the existing installation. Deleting the app can remove its locally stored habit history, so back up anything important before reinstalling.
- The project targets iOS 17 and later. The GitHub build is a real compilation step; if it fails, open the failed workflow run and check the first Xcode error in the build log.
