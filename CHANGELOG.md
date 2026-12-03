# What's New

Release notes for **Gist It** (formerly EnglishHelper), written for the people who use it.

## 2.0.3

**Today's numbers start over at midnight.** If Gist It stayed open — or waiting in the background —
past midnight, **Study** kept showing the day before: the cards answered, the daily goal, today's bar in
**Reviews**. Only closing the app and opening it again put that right. Now the numbers switch to the new
day as soon as you come back to the app, or right at midnight if **Study** is on screen. A practice left
finished overnight closes by itself, and today's set waits on **Study**. When your time zone changes,
the day moves with it.

**How many cards you haven't started.** The **Flashcards** block on **Study** used to repeat the number
of phrases from the **In flashcards** row below it. Its third number now tells you how many cards you
have **not studied yet** — cards that have never come up in a practice and been answered.

## 2.0.2

**In short**

- **Get it and See it are one screen** — text, clipboard, voice, photos and live translation in one place; four tabs instead of five.
- **Online translation is easier to read** — the current sentence stands out, text size in three steps, controls at the bottom.
- **Gist It opens where you left it.**
- **Five starter cards** — idioms of your language for a new, empty deck.
- **Caught shows what's new** — new phrases move to flashcards in one tap; look-alikes of your cards move by a merge.
- **Clearer duplicates and Fix cards** — statistics, final "not duplicates" marks, incomplete cards you can fix one by one.
- **The Paste button works reliably** — no more empty gap, right colors in dark mode.


**Get it and See it on one screen.** Text, clipboard, voice, photos and Online live translation now live
together on **Get it**, leaving four tabs at the bottom (**Study · Say it · Get it · History**). Type a
phrase and tap **Translate** or **Explain** — or pick one of the four sources right below (**Paste**,
**Take a photo**, **From library**, **Speak**): all four run right away in the current mode without an
extra tap. Tap the lightbulb on any phrase from a photo to explain it on the same screen, and tap **Back
to photo** to return to the photo without re-running it. All Lock Screen widgets and the Share sheet keep
opening the exact scenario you picked.

**Easier to follow Online live translation.** The current sentence in the translation pane now stands out
from earlier lines, with a soft top fade, a three-step **Aa** text-size toggle for reading across a table,
a **Hide / Original** toggle when you want the whole screen for translation, a **Jump to live** button if
you scroll up, a live session timer, labeled direction switches (EN → RU / RU → EN), and the listening
controls moved to the bottom within easy thumb reach.

**Gist It opens where you left it.** Close the app on **Study**, **Get it** or **History** —
swiped away, or put aside for a long while — and next time it opens on that screen, not on **Say it**.
If you were in **Caught** or **In flashcards**, it opens in that list; **Get it** opens in
the mode you chose. A Lock Screen widget, the Share sheet or the Online banner still opens its own
screen. What was only for the moment starts fresh: a practice session, Settings, the subscription
offer, an open card, a running Online session.

**Cleaner layout across the main screens.** Fixed a layout issue where bottom controls (such as Online's
listening bar and **New phrase**) could tuck underneath the floating Liquid Glass tab bar, and refined the
**Study** dashboard with larger centered counters and balanced vertical spacing above the tab bar.

**A first set of cards.** Choose your languages — when you start, or later in Settings — and if you
have no flashcards yet, Gist It puts five common idioms of the language you learn into flashcards, with
their translation, an example, synonyms and a note, so your first practice can start right away. Your
own cards are never touched: it happens only when flashcards are empty. It doesn't count against the
free plan's requests.

**The Paste button no longer goes missing.** On **Get it** and **Say it**, with text copied and the
field empty, the place of the **Paste** button could turn into an empty gap that did nothing — and
stayed that way on every screen until you closed the app and opened it again. That button is drawn by
iOS itself, and iOS sometimes stops drawing it for an app that has been open for a long time. Gist It
now notices and puts its own **Paste** button there instead. With that one, iOS may ask "Allow
Paste?" first — answer **Allow Paste** and the text goes into the field as usual.

**Paste keeps up with dark and light.** If the phone switched between light and dark while the Paste
button was on screen, the button kept the old colors — on a dark screen it was a black button you
could hardly see. It now changes with everything else.

**Paste only when there is something to paste.** Copied formatted text that has no plain-text form, or
"text" that is empty or only spaces? The button used to turn into a Paste that pasted nothing, and
**Translate** / **Explain** was gone from the screen. Now the button stays what it was.

**Caught shows what's new.** Every phrase in **Caught** now says where it stands: a phrase you
don't learn yet has a green frame and a **New** tag; one you already learn in flashcards is marked
**Already in flashcards**; one like a phrase you learn, **Looks like a card you learn**. Saving a
phrase you already learn now adds it to Caught all the same (with that mark) — only the very same
phrase already in Caught isn't added twice, and **Generate from a phrase** says so instead of closing
quietly. **From photos** adds every phrase the photos give, the ones you already learn included, and
tells you which were already in flashcards and which were already in Caught. A phrase gets its green frame only once it has been checked — the frames no longer flash on every new phrase and then come off the ones like a card you learn.

**What the duplicate search found.** After **Find duplicates** reads your cards, it says how many
phrases it checked, how many look-alike candidates it found, and how many groups you've marked as not
duplicates. Marked groups are final: no search or check touches them again — tap their line to see them
all, and **Unmark** a group (it goes back on the list of candidates) or **Merge** it there. **Full
re-check** is gone; **Search again** reads your cards anew.

**See what's missing on a card.** **Fix cards** has **Show incomplete cards**: every card without an
example, synonyms or a note, with what it lacks. Fix any one by hand — and if the model can't, you see
the error and its detail. Cards the model answered for but couldn't fill (a word like "an elbow" has
no real synonyms) move to **Nothing to add** and no longer count as cards to fix, so "Only
incomplete" stops offering the same ones over and over.

**Fix cards says what it did.** The progress card counts the cards **changed**, the ones that
needed **no changes**, and the ones left **with an error** (the model didn't answer for them — they're
asked about again next time).

**"the" doesn't hide a duplicate any more.** "light at end of tunnel" and "light at the end of the
tunnel" are the same phrase: a phrase caught from a photo is now marked as like the card you already
learn (and moves only by a merge), and **Find duplicates** puts such pairs in one group. Articles
inside a phrase — "a", "an", "the", and "der", "la"… in the other languages — no longer make two
phrases different.

**A verb and a noun are never duplicates.** "to drain" and "a drain" are two words: Find duplicates no
longer puts them in one group even when a plain "drain" is there too (it's checked against each of
them separately), and never offers to merge them.

**Moving to flashcards: new ones at once, look-alikes by a merge.** A new phrase moves straight away —
swipe it, or **Move new to flashcards** for all of them at once, no question asked. That button
leaves the phrases that look like cards you already learn: those move one at a time, and only by a
merge — Gist It works the merged card out right away and shows it, then you choose **Merge** (one
card, your progress kept) or **Add as a separate card** (the model writes it as a card of its own,
and the two are marked as not duplicates, so Find duplicates won't offer them again).

## 2.0.1

**Fix one card.** See a card that's missing its example, synonyms or note, or one with a mistake? Tap
the **wand** next to the speaker — on the card in In flashcards, or in practice once the answer is
shown — and that card goes through the model again: it's corrected and what's missing is filled in,
right there, and a line under the card says what happened ("The card is updated", or that it was fine
as it is). Your progress on the card isn't touched, and in practice you still rate it yourself.
Without a subscription it shares the free plan's one request every 5 minutes; when that's spent, the
card says so and offers **Subscribe**.

**Moving to flashcards makes a full card.** A phrase that still lacks something — an example, synonyms
or a note on when it's said — is now completed before it moves, so every flashcard is a full card. A
phrase leaves Caught only once it really is in flashcards, one after another, with a progress line
and **Stop** for a long list. If that can't be done — no connection, or the free plan's request limit —
the move stops, says how far it got and why (with **Subscribe** when it was the limit), and the rest
stays in Caught. A phrase that looks like one you already learn is marked in the list, and **Move all**
offers **Move new** (everything but the look-alikes) or **Move all**.

**Faster with a big deck.** With thousands of cards, the Study screen, the start of a practice set and
the lists used to take a second or two to appear, every time. The app now reads your deck once, when it
starts, and keeps it at hand: the dashboard, Start and Continue, and the lists open at once. Settings →
**Disk and memory usage** has a new line, **Phrases and flashcards**: how many phrases and cards you
have, how much room they take on disk, and how much memory they take while the app is open.

**Fix cards doesn't lose a card.** If the model gives no answer for some cards, they aren't skipped:
the sheet says how many, and the next run asks about each of them again, one by one. A card the model
can't handle even on its own is left as it is, and you're told how many. If the service itself stops
answering, the run stops there instead of going on through the deck — and so do the duplicates check
and cards from photos.

**Find duplicates, one thing at a time.** A group's own **Check** joins the same queue as the big one —
tap several in a row and they're asked about together, with one progress line and **Stop**. **Merge all
duplicates** shows its progress and can be stopped, and a group the model is still checking waits for
its answer before it can be merged. Tapping twice no longer merges anything twice.

**Online keeps your last words.** When a live session ends, Gist It now gives the last words more room
to arrive: on a slow connection the wait starts only once everything you said has been sent, and if you
stop right after switching the direction, what you said after the switch is still translated. A
session that ends while the phone is locked — you tapped Stop on the Lock Screen, it went quiet for
five minutes, or a call came in — is saved to History straight away, not when you next open the app.

**Long Online sessions stay smooth.** A lecture or a meeting that runs for an hour or more no longer
makes the transcript heavier to show with every new word: the screen now updates only the part that is
still being written.

**A changed clock no longer closes your day.** If the phone's date was ahead while you practised and was
then put right, those answers used to count as today's on every day until that date came: the daily goal
looked reached, **Start** had nothing to give, and cards you'd answered three times stayed locked. Now
only what you answered today counts for today.

**Deleting a phrase doesn't undo your day.** If you delete a phrase you've already answered today — or
merge it into its duplicate — today's goal keeps that answer. Before, a reached goal could turn into
"4 of 5" and **Start** asked for one more card.

**The text always matches the answer.** Sent a request on Get it or Say it, typed something else while
waiting and went to another screen? The answer still arrives — a request you sent is never dropped —
and the field now shows the text it was for, right away. Before, the new text stayed above an answer
to the old one until you left the screen once more. Changing the mode or the tone while you wait
re-runs what you sent, not the unfinished text.

## 2.0.0 — 2026-11-14

**Flashcards.** Practise the words and phrases you've saved right in the app. Tap **Start** and go
through your cards one by one: see the phrase, recall what it means, tap **Show answer** (or the card)
and say how it went: **Again**, **Hard**, **Good** or **Easy**. Each button shows when you'll see the
card again, and all four look the same — no answer is suggested, you rate every card yourself. Behind
it is FSRS, the spaced-repetition method modern Anki uses: cards you know well come back rarely, cards
you struggle with come back sooner. Every phrase is practised both ways: first you learn to understand
it, and once you recognise it — from the next day — you're also asked to say it from its meaning.
Flashcards are free — everything that runs on your device is.

**A daily goal.** In Settings, choose how many cards a day you plan to study at least: 25, 50, 75, 100
or 150. Cards you're still learning (and ones you got wrong) come first; the rest of the set mixes new
and review cards in proportion to what's waiting, picked at random — overdue cards come up more often,
so none waits forever — and never the same phrase both ways in one set. Phrases you already recognise
get their reverse direction before brand-new phrases start. The whole day is one practice: stop
whenever you like, and **Continue** picks up today's set exactly where you left it. A card you keep
getting wrong is asked at most three times a day, then waits until tomorrow. Reached your goal? Keep
going, 25 cards at a time. Raised the goal during the day? Today's set grows to match. Studied less,
or skipped a day? Nothing is lost — what's due simply waits. A card you answered "Again" counts as
done only once it won't come back that day: the green line shows what's finished, a grey part ahead of
it the cards coming back later today.

**A study dashboard.** Study now opens with your progress: today's cards against your goal (a green
line), what's due, new cards in the set, how many phrases you're learning, your reviews today and over
the last week, and how your cards are spread from new to well known — the learned part (cards you
won't see again for 21 days or more) in green, with how many of all your cards you've learned.

**Caught.** What you save from Say it, Get it and See it now goes to **Caught** — your study list from
before, with everything already in it. Add cards two new ways with **+** — an empty Caught offers both
right on the screen: **Generate from a phrase** (type a phrase in the language you're learning, with
an optional context, on a roomy card; the translation, an example, synonyms and a note are filled in
for you) or **From photos** (below). Swipe a phrase right (or tap its card icon) to move it into
flashcards, or **Move all to flashcards** at once. If a phrase looks like one you already learn ("hit
the roof!" and "to hit the roof"), the app asks first: **Merge** joins it with the card it really is —
your progress stays, and several meanings are numbered on one card — or tells you it's another phrase
after all; **Move separately** keeps them apart. **Move all** can leave such look-alikes in Caught, to
be moved one by one. Swipe left to delete, or **Delete all** in the share menu to
clear the list (it asks first; flashcards aren't touched). **Copy** copies the whole card as four lines (phrase,
translation, example, synonyms), and **Copy all cards** in the share menu copies the list, ready to
paste into another app.

**Cards from photos.** Pick up to ten photos or screenshots, and the phrases worth learning become
cards. A phrase set apart to be learned — like the caption of a language-learning post — becomes one
card, whole, with the translation the picture shows; a post that lists several phrases gives a card
for each. On a page of text, each phrase you highlighted, underlined or circled becomes a card, with
its sentence from the page as the example; unmarked text and the app around it — names, song titles,
comments — are left out. Every card comes with synonyms and a note on when and how it's said. A
progress line shows the photos done in green and the one being read in grey; when it's all done, a
green check, a short chime and a tap. Then the sheet tells you what happened: which phrases were
already in your cards (they aren't added twice), which photos had nothing marked on them, and why a
photo couldn't be read, if one couldn't. Each photo is one request to the model: without a
subscription, one every 5 minutes (shared with explanations); with **Gist It Pro**, no limit.

**In flashcards.** A list of the phrases you're learning, reached from the dashboard. Each phrase shows
both of its cards — Recognize and Recall — with how well you know it (new, learning, young or mature,
in the same tones as the dashboard) and how many times you've reviewed it. Tap a phrase to see its
whole card — both sides, its example and synonyms, when each side comes next, and the cards it's
marked as not a duplicate of — without it counting as practice. Swipe left to delete a phrase.

**Search.** Caught and In flashcards have a search field; it looks in every part of a card — the
phrase, its translation, the example, synonyms and the note.

**Import and export cards.** In flashcards has an import / export menu. **Export cards** saves all your
flashcards — with how well you know each one, and which ones you marked as not duplicates — to a file
you can keep as a backup or move to another device. **Import cards** reads such a file straight into
flashcards, without stopping in Caught: new phrases start as new cards, phrases you already learn keep
their progress, and repeats are skipped. New cards are introduced as your daily goal allows, so even a
deck of thousands arrives gradually.

**Fix cards.** In flashcards' menu has **Fix cards**: it writes everything in lower case (except "I"),
fixes grammar and spelling, gives a single verb its "to" (or the infinitive marker of the language
you're learning) and a single noun its article, and fills in a missing example, synonyms and usage
note — a field that's already filled in is never emptied. The sheet first counts your cards, then lets
you pick: **only the incomplete ones** (missing an example, synonyms or a note) or **all cards**. It
works in batches; its progress line shows what's been sent off (grey) and what's done (green, catching
up). Stop whenever you like — next time it continues where it stopped. Your learning progress isn't
touched. Without a subscription it shares the one-request-every-5-minutes limit with explanations
(it stops and goes on later); with **Gist It Pro**, no limit.

**Find duplicates.** In flashcards' menu has **Find duplicates**: it finds the phrases written alike
once articles, "to", punctuation and word forms are set aside ("sb", "smb" and "someone" count as one
word, but a phrase with "someone" is never the same as one without; a verb and a noun — "to drain"
and "a drain" — are two words, not look-alikes). Alike isn't the same, so inside
each group it proposes only the merges that make sense: exact duplicates (the same phrase with the
same translation) right away, and — after **Check** — the model's: which cards are one phrase in one
meaning, which are one phrase's several meanings (one card, the meanings numbered), and which are
another phrase after all. The merged card is written in dictionary form — "to hit the roof", "a
corkscrew". Each group has two buttons: **Merge** (a duplicate keeps your best-known card; several
meanings keep the less-known one, since the card now asks for all of them) and **Don't merge** — the
cards are then marked as not duplicates of each other, the card shows it, and the next search leaves
them be. **Merge all duplicates** takes the clear cases at once, and **Full re-check** has the model
look again at the groups you marked as not duplicates — after the search got smarter — and shows only
those it now finds duplicates in. The search and exact duplicates are free; the model's **Check** is
part of **Gist It Pro**.

**A clear daily allowance.** Gist It Pro now allows up to 3,000 requests a day — enough to fix or
check thousands of cards in one go. If you ever reach the day's allowance, the app says so plainly and
tells you when it resets, instead of a vague "try again later".

**Questions in a proper sheet.** Before moving everything to flashcards, merging a look-alike or
clearing the translation cache, the app now asks in a clear sheet with full-width buttons — not a
small pop-up bubble.

**The system tab bar.** The bar at the bottom of the screen is now the real iOS Liquid Glass tab bar:
press and drag across it to slide the selection to another screen, as in Apple's own apps.

**More room on every screen.** The screen title now sits in the same row as the Settings button
instead of a row of its own, so Study, See it, Say it, Get it and History all start higher and show
more before the tab bar.

**Steadier swipes between screens.** A swipe that drifts up or down no longer scrolls the screen
while it slides sideways.

## 1.5.3 — 2026-10-15

**Share to any app.** Every card you can copy now has a **Share** button next to **Copy**: the
phrasings on Say it, translations and explanations on Get it, photo translations and explanations on
See it, the live transcript in Online mode, and your past results in History. It opens the iOS share
sheet, so a ready phrase or translation goes straight into WhatsApp, Telegram, Messages, Mail or any
other app, without copying and pasting. What you share is exactly what Copy would copy.

**Copy and share from Study.** Cards in your study list get the same two buttons, **Copy** and
**Share**, next to Play and Explain. With VoiceOver, both are also available as actions on the card.

## 1.5.1 — 2026-10-13

**Swipe between screens.** Swipe left or right anywhere on Study, See it, Say it, Get it or History
to move to the neighbouring screen, in the same order as the tab bar. The screen follows your finger
and slides aside to uncover the next one underneath; let go early and it springs back. With Reduce
Motion on, the screen simply switches. Swipes that already meant something keep working as before:
swipe left on a History item still deletes it, the swipe actions on Study cards still appear, and
dragging inside a text field still moves the cursor. Scrolling up and down is never mistaken for a
swipe.

**A new tab bar.** The bar at the bottom of the screen is redrawn to make the swipes possible. It
looks and works as before: the same five screens, the same Liquid Glass look, and it steps aside while
the keyboard is open. One difference: when you come back to a screen, it now starts scrolled to the
top (what you typed, your results and your chosen modes are kept as before).

**Anonymous usage statistics are switched on.** The feature counts announced in 1.5.0 ("translation
completed", "phrase saved") now actually reach us; earlier builds were missing a setting and sent
nothing. Nothing else changes: bare event names only, never what you type, say or photograph, and no
advertising identifier.

## 1.5.0 — 2026-10-11

**Gist It Pro.** Gist It now has a free plan and a monthly subscription. **Translation stays free
for everyone, with no limits**: Get it → Translate, See it → Translate, and the cards you save to
Study. On the free plan, **explanations and Say it** (both phrasings and phrases for a situation)
share **one request every 5 minutes**. When you hit that limit, the screen says so and offers
**Subscribe** instead of Retry. **Online translation** (the live interpreter) is part of the
subscription. Gist It Pro removes every limit. The offer comes from the App Store itself, with the
price, the renewal period, **Restore Purchases** and the terms right there. Settings has a new
**Subscription** card showing your plan and renewal date, with **Manage subscription** and
**Restore purchases**. TestFlight testers keep every feature unlocked, with no subscription needed.

**Your requests go through Gist It's own server.** Explanations, translations and the live
interpreter now reach Claude and the speech service through our server, and the app proves it's
the genuine Gist It on a real iPhone before it's let in. The app no longer carries any service
keys, so nobody can lift them from it. You won't see any difference in how the app works.

**Screens no longer drift sideways.** A wide photo, a long word with nowhere to break, or a long
status line could make a page slightly wider than the screen, and it would then slide left and right
under your thumb. Every screen now scrolls only up and down.

**Answers are better formed.** Answers are now constrained to the exact shape the app expects
before they leave the model, so "Couldn't parse the response" should be a thing of the past. Long
photo explanations also get more room before they're cut off.

**Settings show how fast each model answers.** The **Service connections** card now lists the
**Translation model**, the **Explanation model** and the **Voice model** by what they do, not by
technical model names. Next to each one, signal-style bars and a word (**Fast** / **Medium** /
**Slow**) show how quickly it answered a test request, and the exact time in seconds is shown too.
Tap the refresh arrow to measure again. The **Models by scenario** section is gone: each task now
always uses the model that suits it best (the quick one for translation, the stronger one for
explanations and Say it), so there is nothing to tune.

**A new analytics service, and crash reports.** Feature counts ("translation completed", "phrase
saved") now go to [Amplitude](https://amplitude.com), stored in the EU, instead of TelemetryDeck.
The rule hasn't changed: bare event names only, **never** what you type, say or photograph, and no
advertising identifier, so there is still no tracking-consent pop-up. Gist It now also sends
**crash reports** through [Sentry](https://sentry.io), so crashes and freezes get fixed without you
having to report them. A crash report contains the technical trace, the device model and the iOS
version. It never contains screenshots or your content. Both now tell the App Store version apart
from test builds, so test runs never skew the numbers.

**Ready for iOS 27.** Built with the iOS 27 SDK, and still runs on iOS 26.

## 1.4.3 — 2026-09-08

**Your live session stays on the Lock Screen.** Start **Get it → Online**, lock the phone, and the
session shows up as a Live Activity banner (and in the Dynamic Island on phones that have one), the
way Voice Memos shows a recording: a pulsing record indicator, the translation direction
(**EN → RU**), a running timer, and **Pause** / **Stop** buttons that work right there — no unlock,
no switching apps. Pause turns the indicator orange; Stop ends the session and saves it to History
as usual. Flipping the direction mid-session updates the banner, and a session that ends on its own
(silence auto-stop, a call, an error) takes the banner down with it. Tapping the banner opens the
Online screen. Live Activities can be switched off for Gist It in iOS Settings; the session itself
is unaffected either way.

**Clean up the Study list in one go.** Next to **+** there is a new **Clean up** button (an
eraser). Tap it and, after a confirmation that shows how many cards are affected, every card you
have marked as **learned** is removed from the list at once — no more swiping them away one by one
after an export. The button is greyed out while nothing is marked learned, and the confirmation is
there because this can't be undone.

**The Paste button no longer gets stuck.** On Say it and Get it the action button turns into
**Paste** while the field is empty and the clipboard holds text. If the clipboard then changed
*outside* the app while it was on screen — you copied something on your Mac (Universal Clipboard),
a password manager wiped it, a Shortcut ran — the app didn't notice: the greyed-out Paste stayed
put with **no Explain / Translate button anywhere**, or, the other way round, the button stayed a
disabled Explain although text was one tap away. The screen now keeps an eye on the clipboard while
it's visible and follows three simple rules: text in the field → Explain / Translate; empty field
and text on the clipboard → Paste; nothing in either → a disabled Explain / Translate. As before,
it only checks *whether* there is text — the clipboard is read solely when you tap Paste.

**See it → Explain no longer fails on photos that deserve a long answer.** When a photo had a lot
to explain (a landmark on a banner, a shop front, an interior with several objects), the explanation
came back in several paragraphs — and the app answered **"Couldn't parse the response. Try again."**
every single time, retries included. The model was separating those paragraphs with raw line breaks
inside its structured reply, and the app's strict reader rejected the whole thing. The reader now
repairs exactly that before decoding, and the prompt asks for properly escaped line breaks up front.
The same fix protects every other answer type (Say it, Get it, cards), which use the same reader.
The photo itself was never the problem: HEIC from the camera roll, orientation, and size were all
handled correctly.

## 1.4.2 — 2026-08-15

**Paste without the pop-up.** The **Paste** button (on Say it and Get it, whenever the field is
empty and your clipboard holds text) is now the system's own paste control — your tap on it *is*
the permission, so iOS no longer asks **"Allow Paste?"** every time you bring text over from
another app. Same one-tap flow, no dialog, ever. The app still never reads your clipboard on its
own: it only checks *whether* there's text until the moment you tap.

**See it remembers what it already did.** Switch a processed photo between **Explain** and
**Translate** freely: each mode's result is now kept for the current photo, so switching back
shows the earlier result **instantly** instead of recognizing the whole photo again (and again).
Bookmarks on translated blocks survive the round-trip. A new photo starts fresh, and switching
modes after an error still retries — that behavior hasn't changed.

**See how much space the app uses.** Settings has a new **Disk usage** card: how much the
translation cache, your history, and the session recordings take on disk, with a total. Text
sizes are estimated from the stored content; audio is the actual size of the recording files.

**Buttons read properly in all six languages.** Button labels no longer break words across lines
(«Удержива-йте» is gone — the hint now reads «Зажмите и говорите») and two-line labels are
centered. The German, Spanish, French, and Italian labels that were too long for the half-width
buttons got shorter wording, and the hold-to-talk and "Listening…" hints are now translated in
French, Spanish, German, and Italian instead of falling back to English.

## 1.4.1 — 2026-07-18

**Online: your live interpreter.** Get it has a third mode — **Online**. Tap **Listen** and the
phone starts translating the speech around you in real time: a lecture, a tour guide, an
announcement, the person across the counter. What's being said appears in a small window in the
original language, and the running **translation streams into the big window** below it, word by
word, without waiting for sentences to finish. Both texts break into **paragraphs at natural
pauses** in the speech, so a long session reads like a conversation, not a wall of words. Tap the
button again (it shows a live sound diagram while listening) to stop.

**Scroll back without losing the thread.** Both windows follow the newest words on their own. Scroll
up to re-read something — the text keeps arriving below in the meantime — and the moment you pull
back down to the bottom, the auto-follow picks up again. The two windows also scroll **together**,
so the original and its translation stay side by side wherever you are in the session.

**Keeps listening when you look away.** Lock the screen or switch to another app — the session keeps
translating until you stop it. If nobody has spoken for **5 minutes**, it stops itself (and saves),
so a forgotten microphone never runs all day.

**Pause without hanging up.** A **Pause** button sits next to Listen: it instantly mutes the
session (nothing is recognized or recorded while you talk privately) and resumes just as
instantly — the connection stays warm the whole time.

**Flip the direction mid-conversation.** A **direction toggle** (EN→RU / RU→EN) sits next to the
buttons — by default the session listens to the language you're learning and translates into your
own. Tap it to answer back: on a running session it draws a **divider line** in both windows and
keeps going in the opposite direction — same session, same recording. Tapped while idle, it just
sets the direction for the next session.

**Copy what you heard.** Both text windows have a copy button — the recognized speech and the
running translation are one tap away from the clipboard.

**Every session is kept — with the sound.** Each listening session lands in **History** with the
full original text, the full translation, and the **original audio**, so you can replay exactly
what was said. And History entries can now be **swiped left to delete** — removing a session also
removes its recording.

**Start it from the Lock Screen.** A seventh widget — **Get it · Online** — joins the six: one tap
and the app opens with a live-translation session **already listening**. (On very first use it asks
for the microphone once, like the other mic widgets.)

**Small things.** Photo **explanations** now land in History too (See it already logged
translations — now both modes do), the photo screen's recognition errors offer a one-tap **Retry**
of the same photo, and the mic button across the app was redesigned into the same pill shape as the
action buttons — with its hint right inside.

## 1.3.3 — 2026-07-12

**Hold to talk.** The mic button now works like a walkie-talkie: **press and hold**, speak, and
**let go** — your words are translated, explained, or turned into phrasings the moment you release,
with no extra tap. The button answers your touch with a small **vibration**, then plays the familiar
recording **chime** — speak after it — and a closing chime confirms the mic is off when you let go.
(The chimes follow the ring/silent switch; the vibration always comes through.)

**Only a deliberate release sends.** If something interrupts the hold — a phone call, a permission
pop-up, Control Center, switching away, or the page scrolling under your finger — the mic simply
turns off and your half-finished sentence is **dropped, not sent**. What's in the field stays there,
so you can hold again and finish the thought.

**Still hands-free from the Lock Screen.** Opening the mic from a widget works as before: it starts
listening on its own (on very first use, right after you allow the microphone), and a single tap on
the button finishes and sends what you said. With **VoiceOver**, the button works as a toggle — one
activation starts listening, the next stops and sends — and its hints now say exactly that, in all
six interface languages.

**Paste in one tap.** Copied something in another app? On **Get it**, while the input field is
empty and your clipboard holds text, the Translate/Explain button becomes **Paste** — one tap drops
the copied text into the field (with a small vibration), and the button turns back into
Translate/Explain for you to fire when ready. Clearing the field brings Paste back; with nothing
typed and nothing copied, the button simply waits, disabled. The app never peeks at your clipboard's
contents on its own — it only checks *whether* there's text (which iOS allows silently) and reads it
solely when you tap Paste.

## 1.3.2 — 2026-07-07

**Anonymous usage insights.** Gist It now counts how often its features are used — a translation
finished, a phrase saved, a deck exported — so future updates can focus on what actually gets used.
What you type, say, or photograph is **never** part of it: the app sends bare event names only
("translation completed"), with no text, no photos, and no way to attach them. Analytics run
through [TelemetryDeck](https://telemetrydeck.com), a privacy-first service that keeps no personal
profiles and uses no advertising identifiers — which is why there's no tracking-consent pop-up:
there is simply nothing to consent to.

## 1.3.1 — 2026-07-02

**A new name: Gist It.** EnglishHelper is now **Gist It** — a name that finally fits what the app
does: help you catch the gist of the world around you and say what you mean, in any of its six
languages, not just English. It's the same app underneath — your saved phrases, history, and
settings are untouched; only the name on your Home screen changes.

**Screens keep their state.** Switch tabs freely: every screen now comes back exactly as you left
it — the generated phrases or translation still on screen, the text they were made from, and your
chosen mode (How to say / What to say, Explain / Translate) and tone. Modes now also survive an app
restart, like the tone always has — and only the mode you pick on the screen itself is remembered:
opening something via a widget, the Share sheet, or an "Explain" button doesn't change your saved
choice. If you edited the input but never pressed the button, the edit is dropped when you leave —
so what's in the field always matches the results below it, and a new set is generated only when
you actually ask for one. Leaving a screen mid-dictation now also switches the microphone off.

**Much steadier on a weak mobile signal.** The connection layer was reworked around bad-network
reality: answers now **stream** from the model, so a long answer is never cut off just for taking
its time (previously a slow photo translation could hit a timeout and be retried at full cost); a
connection that drops right as you ask now fails fast with a clear message — no more sitting on
"processing" for minutes — and the app **re-checks the network before every retry** instead of
retrying into a dead link. The moment you're back online, your last request still re-runs itself.

**Faster app start.** The app's storage now opens in the background during launch instead of
blocking the first screen — startup stays instant even as your history and study list grow.

**Model switch respects the cache.** If you change the model for a scenario in Settings, repeated
requests are answered by that model — not by cached results from the previous one.

**Lock Screen widgets.** Add Gist It to your Lock Screen for one-tap access to a scenario — no
unlocking and tapping through tabs. There are six, one per scenario: **See it · Explain**, **See it ·
Translate**, **Get it · Explain**, **Get it · Translate**, **Say it · How to say**, and **Say it ·
What to say**. Tapping one opens the app straight into that scenario with the **camera ready** (See
it) or the **mic already listening** (Get it / Say it). Each carries its own icon — the scenario's
camera / speech-bubble / mic glyph plus a small badge (a lightbulb for Explain and What-to-say, a
globe for Translate and How-to-say) — so the six are easy to tell apart. The look is yours to pick —
**Standard**, **Bordered**, or **Filled** — when you add or edit a widget. To add them: lock the
phone, touch and hold the Lock Screen, tap **Customize**, tap a widget slot, and pick **Gist It**.

**Any photo works now, including HEIC.** A photo shared or picked in **See it** could fail with an
error when it was in iPhone's default HEIC format. Every photo is now converted to a supported format
(and downscaled, so it uploads faster) before it's sent — so recognition and translation work no
matter where the photo came from.

**Walk away during a long request.** When a recognition or explanation takes a while, you no longer
have to keep the app open and wait. Leave it, and you'll get a notification the moment the result is
ready — tap it to come back to the result on the same screen.

**Smarter translation variants.** **Get it → Translate** now gives more than one translation only when
a word or phrase genuinely has different meanings depending on context (like an idiom that's both
literal and figurative), each with a short note on which sense it is — instead of padding the list
with near-synonyms.

**Instant repeat translations.** Translate or ask for phrasings of text you've already done — **Get
it · Translate**, **Say it · How to say**, **Say it · What to say** — and the result now comes
straight from the app instead of the model: instant, and it doesn't use your connection. Asking for
fresh variants ("other options") still goes to the model. A new **Translation cache** section in
**Settings** shows how much is stored and how often it's been reused, with a button to clear it.

**A newer, sharper model.** Everything except plain translation now runs on Anthropic's latest
**Claude Sonnet 5** — so the phrasings in **Say it**, the explanations, and photo translations come
back more natural and more accurate. Plain **Translate** still uses the faster model for speed. And
**Settings → About** now lists that **fast model** next to the main one, so you can see exactly which
models are in play.

**Fixes**

- **Switching Explain ↔ Translate after an error now retries** the same photo or text, instead of
  leaving the screen stuck on the error.
- **Explaining a phrase from a "See it" card** now explains just that phrase on its own, not the whole
  photo it came from.
- **Your per-scenario model choices now take effect** — plain Translate runs on the faster model as
  intended, and long photo translations are no longer cut short.
- **Sharing into the app** is more reliable at bringing Gist It to the front.

## 1.3.0 — 2026-06-21

**Share straight into the app.** EnglishHelper now shows up in the iOS Share sheet, so you can send
things to it from anywhere. **Share a photo** (from Photos, Safari, a chat…) and it opens in
**See it → Explain** — what the picture shows and the local or cultural context behind it. **Share
text** and it opens in **Get it → Explain** — the meaning, tone, and a familiar comparison for that
phrase. No copy-pasting or switching apps.

**Ask "why this one?" on "Say it".** Every phrasing you get now has a lightbulb. Tap it to learn why
that particular wording works — and how it differs from the other options you were given (for
example, "where have you been" vs. "where were you"). It opens the full Explain breakdown.

**Choose the model for each scenario.** A new section in Settings lets you pick which Claude model
powers **Say it**, **Translate**, and **Explain** separately. **Translate** now uses the faster
**Haiku** by default, so plain translations come back quicker; **Say it** and **Explain** stay on
**Sonnet** for depth. Settings also shows the live connection status of both models.

**Steadier on a weak mobile connection.** On a flaky cellular signal the app now rides out brief
drops (tunnels, lifts, tower hand-offs) instead of failing the instant the connection blinks. When
you're genuinely offline you'll see a clear **"No connection — waiting for the network"** banner, and
the moment you're back online the app **retries your last request automatically** — no tapping
required. Photos are also compressed before upload so they go through faster on a slow link.

**One consistent row of actions on every card.** Play, **Explain**, Copy, and Save now sit together
as a single tidy row of icons on every card — across "Say it", "Get it", "See it", "Study", and
History — so the controls are the same everywhere and the Explain shortcut is always within reach.
The icons are a little smaller and card titles are sized to match the text below them, for a calmer,
cleaner look.

## 1.2.5 — 2026-06-07

**German and Italian, everywhere.** You can now pick **German** or **Italian** as your interface
language, your studied language, or your native language — the whole app is translated into both, and
they work as targets for translation, phrase generation, and explanations just like the existing
languages.

**A welcome screen on first launch.** The first time you open the app it greets you and lets you
choose your three languages — interface, studied, and native — before you start. It opens in your
system language (or English) and switches live as you pick.

**Tidier action buttons on every card.** Play, Copy, and Save (and Explain in History) now sit
together in one row at the top of each card — on "Say it", "Get it", and in History — so the controls
are consistent and easy to find. Tapping a phrase still starts and stops playback as before.

**A slightly more compact look.** On-screen text is one point smaller across the app for a denser,
cleaner layout. The tab bar stays as it was.

**Fixes**

- **"What to say" no longer fails with "Couldn't parse the response."** On broad situations the
  service sometimes wrapped its answer in extra text; the app now reads the real result reliably.
  (Same fix protects every other screen.)
- **The Retry button is no longer hidden behind the tab bar** when something goes wrong on "Say it",
  "Get it", or "See it".
- **No more stray "Request cancelled" message** when you change mode or re-run while a request is
  still in flight.

## 1.2.4 — 2026-06-06

**"Say it" now has two modes.** A selector at the top of the screen lets you choose how it works:

- **How to say** — type or say a thought and get **3** natural phrasings of it in the tone you
  picked (as before): "how do I say I agree with them?", "let me through, please", and so on.
- **What to say** (new) — describe a **situation** ("a doctor's appointment", "booking a car
  service") and get the **most useful phrases for it** — anywhere from 3 to 10, depending on how
  many the app finds genuinely helpful — in the same card format and your chosen tone.

The field hint and the on-screen guidance adapt to the selected mode so the difference is clear, and
the tone selector applies to both.

## 1.2.3 — 2026-06-05

**Copy anything, with a clear confirmation.** Every copy button across the app now flips to a
checkmark with a "Copied" confirmation (and a light haptic), so you always know it worked.

**See it: copy both languages.** On a recognized block, Play / Copy / Explain now sit together on
one row (no wrapping), and you can copy either the text in the language you're learning or its
translation.

**History: copy from your past results.** Translation entries now let you copy both the
studied-language text and the translation, right from the detail view.

**Explain: copy the explanation.** The full explanation can be copied with the same one-tap
confirmation.

## 1.2.2 — 2026-06-04

**Explain now handles whole passages.** When you sent a longer, multi-line text to **Explain** —
for example a photo translation from History with several lines — it used to latch onto a single
word or phrase and explain only that. Now Explain covers the entire text as one coherent whole:
the overall meaning, the overall tone, where such text appears, and a familiar comparison — without
dropping the rest.

## 1.2.1 — 2026-06-04

**Explain anything in a photo.** On the "See it" screen, each recognized block now has an **Explain**
button. Tap it and you jump straight to the **Get it** screen in Explain mode for that phrase — with
the photo sent along, so the explanation fits where the text actually appears (a sign, menu,
screenshot, …). You get the full Get-it screen: play it, save it, copy it, or switch to a plain
translation.

**Explain from History too.** Open any past translation and tap **Explain** on the request to get the
same full breakdown on the Get-it screen.

**Copy from photos.** Each recognized block can be copied to the clipboard in the language you're
learning.

**Snap another photo, faster.** After a photo is recognized you can take or pick a new one right
there, without backing out first.

**Easier to read in Light mode.** Cards now have clearly visible edges on a light background (they
were nearly invisible before).

**History, tidied up.** The request and its translation are now visually distinct, and rows show a
single, clean arrow.

**Polish.** Copying an explanation shows a "Copied ✓" confirmation; the main tabs read
**See it / Say it / Get it**; and the "Get it" field now says it expects text in the language you're
learning (matching the microphone).

## 1.2.0 — 2026-06-04

**Learn any of four languages.** EnglishHelper is no longer English-only. In Settings, pick the
language you're **learning** — **English, Russian, French, or Spanish**. Every screen now works in
that language: it's what you see on the cards, save to your list, and hear spoken aloud.

**Your language, your way.** Separately choose your **native language** (English, Russian, French,
or Spanish). All translations and explanations come back in it.

**Bring text in any language.** Type, dictate, or photograph something in *any* language and the app
figures it out:
- **See it** — snap a sign or menu in any language; read it in the language you're learning, with a
  translation you understand.
- **Say it** — say what you mean in any language; get natural phrasings in the language you're
  learning, with notes in your own.
- **Get it** — paste anything; see and hear it in the language you're learning, understand it in
  your own, and (in Explain mode) get the nuance with a familiar comparison.

**App in four languages.** The interface itself is now available in **French** and **Spanish**,
alongside Russian and English — switch any time in Settings and it changes instantly.

## 1.1.0 — 2026-06-03

**Explain any English expression.** The "Get it" screen now has two modes. Keep using
**Translate** to get the meaning in your language — or switch to the new **Explain** mode to
really understand a phrase: what it actually means, how formal, casual, or blunt it sounds,
when and where it's used, and a familiar comparison from your own language. Type it or say it,
and tap to switch modes any time.

**Pick the tone while you practice.** On the "Say it" screen you can now choose the tone —
**Polite**, **Casual**, or **Slang** — right under the button. Change it and you instantly get
fresh phrasings in that tone. (Tone moved out of Settings, so it's always one tap away.)

**Friendlier screen names.** The three main screens are now **Get it**, **Say it**, and
**See it**.

**Clearer Settings.** "Translate to" is now called **Native language** — the language used for
both translations and explanations.
