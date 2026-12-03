# ProfitLens

ProfitLens is a Flutter app that helps freelancers estimate project profitability. Enter a quote, estimated hours, and expected costs, then log the actual time and expenses as you work.

**[Try the live demo](https://skcodelabs.github.io/profitlens/)**

## Features

- **Dashboard** — See your projects, total quoted value, logged expenses, and net earnings at the quoted price.
- **Create Project** — Add the client, quote, deadline, and estimates. Enter an optional target hourly rate to calculate your minimum acceptable quote.
- **Project Analysis** — Log hours and expenses, then see how your hourly earnings compare with the original estimate.

## Example

For a $500 website project estimated at 15 hours and $30 in expenses, the estimated hourly earnings are $31.33. If the work takes 20 hours and costs $40, the project nets $460 at the quoted price, or $23.00 per hour.

## Run locally

Install the Flutter SDK, then run:

```bash
git clone https://github.com/skcodelabs/profitlens.git
cd profitlens
flutter pub get
flutter run -d chrome
```

## Technology

Built with Flutter and Dart. Projects are stored in memory and clear when the app restarts or the browser refreshes.