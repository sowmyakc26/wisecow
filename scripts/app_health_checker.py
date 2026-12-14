import urllib.request
import urllib.error
import ssl
import sys
from datetime import datetime

URL = sys.argv[1] if len(sys.argv) > 1 else "https://wisecow.local"

def check_health(target_url):
    timestamp = datetime.now().strftime("%Y-%m-%d %H:%M:%S")
    ctx = ssl.create_default_context()
    ctx.check_hostname = False
    ctx.verify_mode = ssl.CERT_NONE
    try:
        req = urllib.request.Request(target_url, method="GET")
        with urllib.request.urlopen(req, timeout=5, context=ctx) as response:
            status_code = response.getcode()
            if 200 <= status_code < 300:
                print(f"[{timestamp}] UP - {target_url} responded with status {status_code}")
            else:
                print(f"[{timestamp}] DOWN - {target_url} returned unexpected status {status_code}")
    except urllib.error.HTTPError as e:
        print(f"[{timestamp}] DOWN - {target_url} returned HTTP error {e.code}")
    except Exception as e:
        print(f"[{timestamp}] DOWN - {target_url} is unreachable ({e})")

if __name__ == "__main__":
    check_health(URL)
