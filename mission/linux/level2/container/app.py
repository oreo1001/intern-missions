import time

STATUS_PATH = "/var/app/data/status.txt"

i = 0
while True:
    i += 1
    print(f"INFO heartbeat #{i}", flush=True)
    if i % 20 == 0:
        try:
            with open(STATUS_PATH, "w") as f:
                f.write("ok\n")
            print("INFO status flushed ok", flush=True)
        except OSError as e:
            print(f"ERROR failed to write status to {STATUS_PATH}: {e}", flush=True)
    time.sleep(0.05)
