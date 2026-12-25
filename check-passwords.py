"""Check the installer policy using synthetic input only."""
import ctypes as c
import secrets

pw = c.CDLL("libpwquality.so.1")
pw.pwquality_default_settings.restype = c.c_void_p
settings = c.c_void_p(pw.pwquality_default_settings())
if not settings or pw.pwquality_read_config(settings, None, None):
    raise SystemExit("Cannot read pwquality settings")
for option in (b"minlen=0", b"minclass=0"):
    if pw.pwquality_set_option(settings, option):
        raise SystemExit("Invalid policy")
for n in (16, 32, 64):
    value = secrets.token_urlsafe(n)[:n].encode()
    score = pw.pwquality_check(settings, value, None, b"tester", None)
    if score < 40:
        raise SystemExit(f"pwquality {n}: {score}")
    print(f"pwquality {n}: OK")
if pw.pwquality_check(settings, b"123", None, b"tester", None) >= 0:
    raise SystemExit("Weak password accepted")
