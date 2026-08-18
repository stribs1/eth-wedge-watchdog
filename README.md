# eth-wedge-watchdog

A small watchdog for a specific flaky-NIC failure mode: an Ethernet link that
stays "up" but silently renegotiates down to a lower speed (e.g. 100Mb/s
instead of 1000Mb/s) and stays wedged there instead of recovering on its own.
If `check-eth-wedge.sh` sees the link up at a non-gigabit speed for longer
than a threshold, it reboots the machine.

This is a blunt fix (reboot, not `ethtool -s` renegotiation) because the
underlying wedge in the reference case didn't clear with a soft renegotiate —
only a full reboot reliably restored gigabit link. If your NIC/driver
recovers with `ethtool -s eth0 speed 1000 duplex full autoneg on`, that's a
much less disruptive fix to try first.

## Requirements

- `ethtool`
- systemd (for the timer-based scheduling)
- root (to reboot, and to install the timer unit)

## Setup

1. Install the script:
   ```bash
   sudo cp check-eth-wedge.sh /usr/local/bin/check-eth-wedge.sh
   sudo chmod 755 /usr/local/bin/check-eth-wedge.sh
   ```

2. Edit `IFACE` at the top of the script to your interface name (find it
   with `ip link`).

3. Copy the unit files, editing the placeholders first:
   ```bash
   sudo cp eth-wedge-watchdog.service.example /etc/systemd/system/eth-wedge-watchdog.service
   sudo cp eth-wedge-watchdog.timer.example /etc/systemd/system/eth-wedge-watchdog.timer
   ```
   Update the `Description=` line in the `.service` file to match your NIC
   name/model if you want it accurate (it's cosmetic — the script itself
   reads `IFACE` from its own config, not from the unit file).

4. Enable:
   ```bash
   sudo systemctl daemon-reload
   sudo systemctl enable --now eth-wedge-watchdog.timer
   ```

By default the timer runs the check every minute, and the script reboots
if the link has been up-but-wedged at a non-gigabit speed for 5 minutes
(`THRESHOLD_SEC=300` in the script) — both are safe to tune.
