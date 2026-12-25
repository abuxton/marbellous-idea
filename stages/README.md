# Stages

One folder per stage, named `NN-topic`, for example `01-one-beam`. Each holds:

- `README.md`: the guide, with the wiring
- `teach.sh`: the lesson
- one folder per sketch

## How every stage is taught

Any stage with building, wiring or programming follows [pihut-advent](https://github.com/abuxton/pihut-advent): the lesson is a **do-nothing script**. Every step explains itself and shows the exact command, and **nothing runs unless you choose it**.

Each lesson goes in this order:

1. **Open the guide.** It stays open beside the terminal.
2. **The theory, with a brew.** What we're building and why it works.
3. **Build the circuit, by hand.** Unplug first, then one step per part, naming every wire and pin. Finish with "Check before you power up".
4. **Test the parts.** Is the board there? Does each part work on its own?
5. **Code, one idea at a time.** Small sketches, each shown before it's uploaded, with what you should see.
6. **If it doesn't work.** Symptoms and likely causes.
7. **Save your work.** A commit step, with `git status` first. Nothing is pushed for you.
8. **Recap.** What you learned, and whether to leave the circuit up for the next stage.

Every lesson can be read without doing anything:

```bash
./stages/01-one-beam/teach.sh --help      # what's covered, modes, keys
./stages/01-one-beam/teach.sh --list      # the steps, in order
./stages/01-one-beam/teach.sh --dry-run   # read it all, run nothing
./stages/01-one-beam/teach.sh --from 5    # resume at step 5
```

Physical work counts too. Fitting a sensor to the kit is a list of by-hand steps, each ending in a test.

Lessons are written one stage at a time, so each can use what the last one taught us.
