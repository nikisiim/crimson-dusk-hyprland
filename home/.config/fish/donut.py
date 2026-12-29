# The classic spinning donut (after Andy Sloane's donut.c), shaded from dark red to cream. Ctrl+C or Q quits.
import math, select, shutil, sys, termios, tty

SHADES = ".,-~:;=!*#$@"
STOPS = [(0x8a, 0x10, 0x1c), (0xc0, 0x10, 0x1f), (0xe0, 0x45, 0x4f), (0xdd, 0xd6, 0xbb)]

def colour(i):
    p = i / (len(SHADES) - 1) * (len(STOPS) - 1)
    a = min(int(p), len(STOPS) - 2)
    return "\033[38;2;%d;%d;%dm" % tuple(round(x + (y - x) * (p - a)) for x, y in zip(STOPS[a], STOPS[a + 1]))

def frame(A, B, w, h):
    screen, depth = [" "] * (w * h), [0.0] * (w * h)
    k = min(w * 0.35, h * 0.75) * 5 / 3    # size on screen; characters are twice as tall as wide
    for t in range(0, 628, 7):
        ct, st = math.cos(t / 100), math.sin(t / 100)
        for p in range(0, 628, 2):
            cp, sp = math.cos(p / 100), math.sin(p / 100)
            cx, cy = 2 + ct, st
            x = cx * (math.cos(B) * cp + math.sin(A) * math.sin(B) * sp) - cy * math.cos(A) * math.sin(B)
            y = cx * (math.sin(B) * cp - math.sin(A) * math.cos(B) * sp) + cy * math.cos(A) * math.cos(B)
            z = 1 / (5 + math.cos(A) * cx * sp + cy * math.sin(A))
            col, row = int(w / 2 + k * z * x), int(h / 2 - k / 2 * z * y)
            light = (cp * ct * math.sin(B) - math.cos(A) * ct * sp - math.sin(A) * st
                     + math.cos(B) * (math.cos(A) * st - ct * math.sin(A) * sp))
            i = col + w * row
            if 0 <= col < w and 0 <= row < h and z > depth[i]:
                depth[i] = z
                n = max(0, min(int(light * 8), len(SHADES) - 1))
                screen[i] = colour(n) + SHADES[n]
    return "\n".join("".join(screen[r * w:(r + 1) * w]) for r in range(h))

def main():
    old = termios.tcgetattr(0)
    A = B = 0.0
    try:
        tty.setcbreak(0)
        sys.stdout.write("\033[?1049h\033[?25l")
        while True:
            w, h = shutil.get_terminal_size()
            sys.stdout.write("\033[H\033[2J" + frame(A, B, w, h - 1) + "\033[0m")
            sys.stdout.flush()
            if select.select([0], [], [], 0.03)[0] and sys.stdin.read(1) in "qQ":
                break
            A, B = A + 0.07, B + 0.03
    except KeyboardInterrupt:
        pass
    finally:
        termios.tcsetattr(0, termios.TCSADRAIN, old)
        sys.stdout.write("\033[0m\033[?25h\033[?1049l")

if sys.argv[1:] == ["test"]:
    pic = frame(1.0, 1.0, 80, 30)
    assert pic.count("\n") == 29 and sum(pic.count(c) for c in "#$@") > 0
    print("ok")
else:
    main()
