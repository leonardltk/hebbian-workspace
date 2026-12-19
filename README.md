# Hebbian Robotics · SO-101 workspace

Use this repository to host the single-arm MuJoCo simulator on Apple Silicon. Teammates who already have a RUA endpoint can start with [the standalone Python project](https://github.com/leonardltk/hebbian-hackathon). They only need access to that repository and the chosen server.

## On the prepared Mac

Run these commands from the parent checkout. Check the status first. If there is no running simulator, start one and leave the terminal open.

```bash
./simulate.sh status
./simulate.sh --verify
```

Wait for **Ready for clients** on `http://127.0.0.1:8792`. The server listens on loopback. Verification moves only the newly launched MuJoCo arm, opens the gripper and saves two JPEGs. Without `--verify`, the launcher waits for feedback without requesting motion. Use `--verify --once` for an isolated test that exits. There is no separate desktop viewer in this launch mode.

In another terminal in the same checkout, read state and refresh the cameras.

```bash
(cd hackathon && uv run --locked python check_connection.py)
(cd experiments && uv run --locked python snapshot.py)
open experiments/artifacts/latest/sim_overview.jpg experiments/artifacts/latest/sim_wrist.jpg
```

Press Ctrl-C in the launching terminal or run `./simulate.sh stop`. For a second instance use `./simulate.sh --port 18792`, `./simulate.sh status 18792` and `./simulate.sh stop 18792`. The status and stop commands check the listening process and its launcher against this checkout.

## Live OpenAI practice

Confirm the simulator identity, fresh joint readings and absence of faults. The parent shortcut reads only `OPENAI_API_KEY` from the ignored root `.env` and pins the agent to this checkout’s local simulator. Leave credentials out of Git. Only the live agent needs API access and may incur charges.

```bash
./run-agent.sh --camera sim_overview "Move shoulder_pan to +0.12 rad and wrist_flex to +1.60 rad in one short joint move. Keep the other joints near their current angles. Leave the gripper unchanged. Report measured results and finish."
```

Use `--model` to override the model, or omit `--camera` for state-only input. The example sends the task, state, selected simulated images and tool results to OpenAI. It uses stored Responses API turns and disables RUA session recording. The run stops after six turns or 120 seconds. Inspect the measured state after each job. Repeating an absolute target may produce little movement.

## Fresh native setup

Authenticate Git as an account with read access to the three private repositories. Use Xcode Command Line Tools, Homebrew, Git and [uv](https://docs.astral.sh/uv/). Run `xcode-select --install` only if the Apple tools are missing. Check available space before building. This run started with about 21 GiB free and the Rust target directory grew to about 5 GiB.

```bash
git clone --recurse-submodules https://github.com/leonardltk/hebbian-workspace.git 2026_12_20-HebbianHackathon
cd 2026_12_20-HebbianHackathon
brew install protobuf rustup
export PATH="/opt/homebrew/opt/rustup/bin:$PATH"
rustup toolchain install 1.100.1 --profile minimal --component rustfmt,clippy,rust-analyzer --no-self-update
uv venv --python 3.14 .local/tools
uv pip install --python .local/tools/bin/python uv==0.14.0
./build-macos.sh
./simulate.sh --verify
```

The workspace-local uv supports the upstream relative dependency cutoff. The build follows [Hebbian’s source instructions](https://github.com/Hebbian-Robotics/rua/blob/45d359c/docs/install-from-source.md). It runs `uv run --locked rua-dev setup` in `rua/` and builds the server, CLI and media companion using Apple Clang. The first launch also fetches Hebbian’s pinned MuJoCo model. No changes to the upstream checkout or system Rust defaults are required.

## Work across repositories

| Path | Verified revision | Purpose |
| --- | --- | --- |
| [rua](https://github.com/Hebbian-Robotics/rua/tree/45d359c4540dd4cf2234f6a84bcf604a56111c4e) | `45d359c4` | Upstream server, CLI, fixture and original examples |
| [experiments](https://github.com/leonardltk/hebbian-experiments) | `708c33a` | Local launcher, verification and snapshot scripts |
| [hackathon](https://github.com/leonardltk/hebbian-hackathon) | `e9edbf0` | Independent team client, tests and agent |

A recursive clone checks out the pinned submodules in detached HEAD mode. Switch to a branch in the child repository before editing it. Push the child commit first, then commit the updated pin in the parent. After pulling the parent, run `git submodule update --init --recursive`.

For an authorized shared endpoint configure `RUA_API_URL`, optional `RUA_ROBOT` and `RUA_API_TOKEN` in the team checkout. Each teammate must use their own credentials. The team connection check only reads feedback. The starter agent is limited to the single-arm simulation profile. Keep hardware work separate until the [physical checklist](TODO.md) is complete.

## Verification record · 19 December 2026

- macOS on Apple Silicon, Python 3.14.5, uv 0.14.0, rustc 1.100.1, Apple Clang 21 and protoc 37.0. The build prepared 24 pinned assets and all three native binaries. A second build reused them.
- The single-arm fixture reported fresh, changing samples on five joints. Hebbian’s `hello_robot.py --no-record` moved the tool near (0.180, 0, 0.158) m and opened the gripper to 0.986. Both overview and wrist cameras returned decodable 640 × 480 JPEGs. A second run on port 18792 passed.
- A separate team clone passed four offline tests and read live feedback using the published RUA 0.3.0 wheel. A closed endpoint failed without connecting elsewhere. This checkout also worked with uv 0.8.17 for the team client alone.
- A GPT-6.3 Astra run using the overview camera completed one joint job. Measured shoulder pan changed from 0.0038 to 0.1200 rad and wrist flex from 1.6583 to 1.6040 rad. The arm returned to holding without a fault.

## Troubleshooting and pending work

- **Configuration error** — The [quickstart](https://github.com/Hebbian-Robotics/rua/blob/45d359c/docs/simulation.md) still uses top-level arms and controllers in server.json. The pinned server [rejects those fields](https://github.com/Hebbian-Robotics/rua/blob/45d359c/server/src/serve/configuration.rs#L61-L83). The launcher writes a temporary controller record using [Hebbian’s configuration format](https://github.com/Hebbian-Robotics/rua/blob/45d359c/docs/controller-configuration.md) and checks it before starting. Do not substitute bare `serve`, which can discover hardware.
- **HTTP 502 on snapshots** — The server forwards to its configured media port. The launcher selects an available nonzero loopback port. Port zero failed during testing.
- **HTTP 422 on joint targets** — A measured joint may settle just outside its command range. The initial model job copied a wrist reading of 1.6583 rad above the 1.65806 upper limit. After confirming no movement or fault, a target of 1.60 rad succeeded. Check state and limits before retrying. Never widen the limits to make a command pass.
- **Build warning** — Cargo reported a future compatibility warning for the upstream dependency `block 0.1.6`. The pinned toolchain built and ran successfully. Colima was not needed or tested.
- **Event day** — Confirm the assigned robot, operator, credentials and collaborator access. No physical hardware has been tested. The [event guide](https://luma.com/8lkh4gy4) requires a GitHub link by 5 PM Singapore time. Verify that the reviewers can access the team repository before submitting.
