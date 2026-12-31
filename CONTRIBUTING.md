# Contributing to NightKit

Thanks for helping. This is what we expect of a pull request, whether you wrote the code or an agent did. [AGENTS.md](AGENTS.md) has the technical side: building, testing and the design rules.

NightKit is the design system [Nightkite](https://github.com/Patels-Labs/nightkite) is built from, and a package any Mac app can use. A change here reaches all of them.

## Before you start

- **Bugs and small fixes:** go ahead and open a PR. If there's an issue for it, link it.
- **A new component, or a change to how one looks, moves or is called:** open [an issue](https://github.com/Patels-Labs/NightKit/issues/new) first. See [Discuss it first](#discuss-it-first).
- **Security problems:** report them privately, through [Nightkite's security page](https://github.com/Patels-Labs/nightkite/security/advisories/new). Never in an issue or a PR.

## Discuss it first

**A change to the interface has to be discussed before its PR can be approved**, and here that's most changes. Start with an issue, ideally before you build it: what it's for, where it would be used, and a sketch or screenshot.

The discussion settles three things:

1. **Does it belong here?** A component should be useful to more than one app. If only Nightkite needs it, it goes in Nightkite.
2. **Does it follow [Glass & Motion](https://github.com/Patels-Labs/glint/blob/main/docs/design-system.md)?** And does macOS already have a control that does the job?
3. **Is the API right?** Other apps will depend on it, and changing it later breaks them.

## Using AI

Use whatever tools you like. But the PR is yours. You should be able to say what it does and why it's done that way, and answer review questions yourself. We don't expect you to have read every line of the diff. We do expect you to have used the result.

## Test it yourself

**A person has to try the change before the PR is opened.** Passing tests, or an agent saying it works, isn't enough: tests can't tell you how a control feels.

- Use it in the demo (`swift run NightKitDemo`), in light and dark. Click it, drag it, and interrupt its animation halfway.
- Try it with the keyboard, VoiceOver, Reduce Motion and Increase Contrast.
- Try it in a real app too. [AGENTS.md](AGENTS.md#pull-requests) says how to use your branch in Nightkite.
- In the PR, say what you tried and what you couldn't. Add screenshots, or a recording if it moves.

## Keep it light

An app may show a component hundreds of times, in a list that's scrolling. **Measure what your change costs and put the numbers in the PR.**

- Measure a release build (`swift run -c release NightKitDemo`), with Instruments. Debug builds are slower and will mislead you.
- Check that animation and scrolling don't drop frames. A frame has 8.3 ms on a 120 Hz screen and 16.7 ms on a 60 Hz one.
- Check that it uses next to no CPU when nothing is moving. An animation that never stops is the usual mistake.
- Compare before and after, and say which Mac you used.

[Nightkite's commit graph](https://github.com/Patels-Labs/nightkite/pull/119) is a good example. Its first version missed about half its frames in a hard fling through a large repository. Measuring showed that, the list was rebuilt, and the PR has both sets of numbers.

## Commits

- **Use [Conventional Commits](https://www.conventionalcommits.org)**: `feat: …`, `fix: …`, `perf: …`, `refactor: …`, `docs: …`, `test: …`, `ci: …`, `chore: …`.
- **One piece of work per commit.** Don't put a whole PR in a single commit. A new component might be the component with its tests, then its place in the gallery and README. A small fix can be one commit.
- Each commit should build by itself, so a reviewer can follow them in order and `git bisect` works.
- Say what changed: `fix: a menu's popover stays put when its value changes length`, not `fix: updates` or `wip`. Tidy up the history before you ask for a review.

## Pull requests

**Keep each PR to one thing.** Two unrelated fixes are two PRs.

**The title is a Conventional Commit too**, because the version and changelog are written from it. Add `!` when the change breaks apps that use NightKit, and say in the description what they need to do.

**Write the description for the person reviewing it.** It should say:

- what changes, and why it's needed
- how it works, where the diff doesn't make that obvious
- what you tested, and what you couldn't
- anything you're unsure of, or want looked at closely
- screenshots and measurements, as above

A few honest sentences are better than a page of headings. Please don't paste an agent's summary that lists the files changed, repeats the diff or calls the change “robust” and “comprehensive”. We'll ask you to rewrite it.

## Review

A PR needs passing CI and an approval to merge, and pushing new commits clears the approval. Reply to review comments, even if only to say why you disagree. We may turn down a change that works but doesn't fit, which is why it's worth asking first.

Be kind, and assume the other person means well.

## Licence

What you contribute is under this repo's licence, [MIT](LICENSE). Only send work you have the right to give, and say where any code you copied came from.
