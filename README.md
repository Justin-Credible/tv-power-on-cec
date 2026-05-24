# Raspberry Pi HDMI-CEC TV Power-On Setup

This setup powers on your TV during boot using HDMI-CEC.

Overview:
- TV is visible on the CEC bus as device `#0`.
```
$ echo "scan" | cec-client -t p -s -d 1
== using device type 'playback device'
opening a connection to the CEC adapter...
requesting CEC bus information ...
CEC bus information
===================
device #0: TV
address:       0.0.0.0
active source: no
vendor:        Vizio
osd string:    TV
CEC version:   1.4
power status:  on
language:      eng


device #4: Playback 1
address:       1.0.0.0
active source: no
vendor:        Pulse Eight
osd string:    CECTester
CEC version:   1.4
power status:  on
language:      eng
```
- This command wakes the TV from standby:

```sh
echo "on 0" | cec-client -t p -s -d 1
```

## 1) Install dependency on the Pi

```sh
sudo apt update
sudo apt install -y cec-utils
```

## 2) Copy script and service from this folder

From the repo directory on the Pi:

```sh
sudo install -m 0755 tv-on-cec.sh /usr/local/bin/tv-on-cec.sh
sudo install -m 0644 tv-on-cec.service /etc/systemd/system/tv-on-cec.service
```

## 3) Enable and start service

```sh
sudo systemctl daemon-reload
sudo systemctl enable tv-on-cec.service
sudo systemctl start tv-on-cec.service
sudo systemctl status tv-on-cec.service --no-pager
```

## 4) Verify after reboot

```sh
sudo reboot
```

After reboot:

```sh
systemctl status tv-on-cec.service --no-pager
echo scan | cec-client -t p -s -d 1
```

## Optional tuning

The script supports environment overrides:
- `INITIAL_DELAY` (default `12` seconds)
- `MAX_TRIES` (default `8`)
- `SLEEP_BETWEEN` (default `4` seconds)

To tune these without editing the script:

```sh
sudo systemctl edit tv-on-cec.service
```

Add:

```ini
[Service]
Environment=INITIAL_DELAY=15
Environment=MAX_TRIES=10
Environment=SLEEP_BETWEEN=5
```

Then apply:

```sh
sudo systemctl daemon-reload
sudo systemctl restart tv-on-cec.service
```

## Troubleshooting

1. Confirm TV appears as device `#0` in `scan` output.
2. If TV is missing, check cable, HDMI port, and TV CEC settings.
3. Keep Pi connected directly to TV (avoid switches/AVRs while testing).
4. Check logs:

```sh
journalctl -u tv-on-cec.service -b --no-pager
```
