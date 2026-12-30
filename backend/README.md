# Additional messages

`messages.json` holds the messages the app downloads on top of the 40 starters in
`assets/messages/seed.json`. Merging a change to it into `main` publishes it to
GitHub Pages as `/messages`.

## Add a message

Add an object to the list, open a pull request and merge it once the checks pass:

```json
[
  {
    "id": "new-moon-wish",
    "title": "Make a quiet wish",
    "body": "The new moon is listening. Say it once, softly, and let it go.",
    "theme": "sky",
    "updatedAt": "2026-12-30T00:00:00Z"
  }
]
```

- `id`: any new, unique text. Don't start it with `starter-`.
- `title`: up to 60 characters.
- `body`: up to 300 characters.
- `theme`: what it is about, which sets the picture, color and name on its card.
  One of `trust`, `guidance`, `sky`, `nature`, `rest`, `courage`, `healing`,
  `selfWorth`, `connection` or `joy`.
- `updatedAt`: when you wrote or last changed the message, in UTC.

## Correct a message

Change its `title`, `body` or `theme`, set `updatedAt` to now, and keep the `id`. To
correct a starter message, add an object with its ID, such as `starter-07`, and
the full new text. Keep that object in the list afterwards.

## When it appears

1. Once Flutter CI passes on `main`, the "Publish messages" workflow publishes
   the file. This usually takes some minutes.
2. Each phone downloads the file about once a day, when it is online and the
   system lets the app run. To get it sooner, tap "Check for new messages" in
   the app's Settings. GitHub Pages may serve the older file for several more
   minutes after publishing.
3. A new message joins the rotation after the notifications already planned, up
   to 60. With angel times only, that can take about a week. A correction shows
   as soon as the phone has downloaded it.

To publish again without a change, run "Publish messages" by hand on `main` from
the Actions tab. It publishes the newest commit that passed Flutter CI.

## Why IDs never change

The app recognizes a message by its ID. Under a new ID, phones that already have
the message would keep the old one and add the new one as a duplicate. Removing a
message doesn't remove it from those phones either. A pull request that removes
or renames an ID on `main` therefore fails. Correct the text instead.
