# Composition Coach

An Android app that lays a framing guide, such as a rule-of-thirds grid or a golden spiral, over your phone's own camera and teaches you how to use it as you shoot. I built it to learn photo composition in the moment, not from a book afterwards.

## Who it's for
Phone photographers who want better-framed photos without a new camera or a course.

## What it does
- Offers 12 composition guides, grouped from beginner to advanced.
- Shows the chosen guide over the phone's normal camera app, so photo quality is unchanged.
- Gives a one-line tip on what to look for when you switch a guide on.
- Has a page for each guide: what it is, how to spot it, how to set up the shot, the common mistake, and three example images.
- Lets you nudge the grid once so it lines up with your camera.

## What goes wrong without it
Apps with their own camera can't match the built-in camera's photo quality, and a plain grid doesn't tell you what to do with it.

## How it's built
- Flutter (Dart), for Android.
- Guides are drawn in a system overlay that passes touches through to the camera beneath.
- Lesson text comes from a researched reference, `composition-frameworks.md`.
- Example images were made with an AI image model by a script in `scripts/`.

## How to run it
With Flutter and the Android tools installed, run `flutter build apk --debug` and install the APK.
