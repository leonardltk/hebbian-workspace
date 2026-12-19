# SO-101 event checklist

Simulation does not verify physical hardware. Work with the organizer and the assigned operator. Keep each item open until checked on the actual arm.

## Identify the setup

- [ ] Confirm the team’s robot ID, connection type, who can control the arm and who can cut power. Confirm access to the private submission repository and check the day's rules.
- [ ] **Assigned arm** — Follow the [cloud quickstart](https://github.com/Hebbian-Robotics/rua/blob/45d359c/docs/cloud-quickstart.md). Confirm the API origin, sign-in, robot assignment and camera names. Keep the short-lived token local.
- [ ] **Direct USB only** — Follow the [local guide](https://github.com/Hebbian-Robotics/rua/blob/45d359c/docs/getting-started.md). Match the adapter to the arm and confirm its existing calibration. Ask the organizer before any changes. For a new arm follow [calibration](https://github.com/Hebbian-Robotics/rua/blob/45d359c/docs/so101-calibration.md) with the arm supported, torque off and server stopped.
- [ ] Set `RUA_API_URL` and `RUA_ROBOT` for this assignment. With motion disabled, run `uv run --locked python check_connection.py` in the team repo. Confirm the intended robot and fresh joint readings. Resolve stale feedback or faults with the operator.

## Before motion

- [ ] Check the mount, gripper, cables and clearances. Clear the entire workspace and return path. Locate and keep the physical power cutoff within reach.
- [ ] With torque off compare the real joints and gripper with the viewer. Verify camera orientation and live images. Resolve any mismatch before enabling.
- [ ] Agree on one operator and the stop procedure. Follow [manual control](https://github.com/Hebbian-Robotics/rua/blob/45d359c/docs/so101-manual-control.md) for a supervised hold, current-pose preview and first approved motion.
- [ ] Check the return path and follow the documented disable procedure before changing modes. Run an observation-only check first. The starter agent is for simulation. Review hardware behavior separately with the organizer before adapting it.
- [ ] Supervise any authorized run continuously. Keep the stop controls and power cutoff accessible. Stop if the robot, feedback or surroundings differ from expectations.
- [ ] At handoff, confirm no jobs remain and follow the organizer's shutdown procedure. Remove local tokens and verify no credentials or private recordings are in the submission.
