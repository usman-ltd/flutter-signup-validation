# Social media sign-up and validation

A Flutter practice form inspired by LinkedIn. Use sample details only. The demo does not connect to LinkedIn, store credentials, or create real accounts.

## Run

With Flutter installed, open the repository root and run the following commands.

```sh
flutter pub get
flutter test
flutter run -d chrome
```

The repository includes a web entry point. To use an Android device with a configured Android SDK, run `flutter create --platforms=android --project-name=signup_validation .` once, then `flutter run` and select the device.

## Try the form

1. Submit empty fields to see all four required-field messages. Try a two-letter name, an incomplete email, a short password and a different confirmation to see the other errors.
2. Enter `Ali Khan`, `test@gmail.com` and the same sample password of at least eight characters in both password fields. The email field shows **User already exists**. The lookup ignores case and surrounding spaces.
3. Change only the email to `ali.khan@example.org` and tap **Agree & Join**. The success dialog opens. Tap **OK** to clear the form.

## Implementation

- [Form and dialog](lib/main.dart) use a scrollable Flutter Form, four TextFormField controls, independent password visibility controls and an AlertDialog.
- [Validators](lib/validation.dart) require a trimmed name of at least three characters, a formatted email, eight or more password characters and an exact match. The duplicate check uses a fixed local set.
- [Tests](test/signup_test.dart) exercise the validators, small-screen scrolling, error states, success and reset.

The [Flutter workflow](../../actions) runs the tests and captures the rendered widget tree as PNGs. Download the `signup-screens` artifact from a recent run. To capture locally, set `DEMO_FONT` and `DEMO_BOLD` to regular and bold TrueType font paths before running `flutter test`. Images are written to `build/screenshots/`.
