#!/usr/bin/env bash
exec swayidle -w \
  timeout 900 'for m in $(mmsg get all-monitors | jq -r .monitors[].name); do mmsg dispatch sleep_monitor,"$m"; done' \
  resume 'for m in $(mmsg get all-monitors | jq -r .monitors[].name); do mmsg dispatch wakeup_monitor,"$m"; done' \
  before-sleep 'dms ipc call lock lock'
