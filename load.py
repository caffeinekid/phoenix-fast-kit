# Runs the code a kit made for this very computer: python3 load.py <file>
import ctypes, sys
d = ctypes.CDLL(sys.argv[1]); d.px_t.restype = ctypes.c_double
ok = d.px_t(10) == 192.5 and d.px_i(20, 3) == 28
print('ok   its code runs here' if ok else 'FAIL its code gives the wrong answer'); sys.exit(not ok)
