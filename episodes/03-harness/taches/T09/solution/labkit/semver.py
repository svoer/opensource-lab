def _analyser(v):
    t = v.strip()
    if t[:1] in ("v", "V"):
        t = t[1:]
    noyau, tiret, pre = t.partition("-")
    parties = noyau.split(".")
    if not noyau or len(parties) > 3 or not all(p.isdigit() for p in parties):
        raise ValueError(f"version mal formée : {v!r}")
    nombres = [int(p) for p in parties] + [0] * (3 - len(parties))
    morceaux = pre.split(".") if tiret else []
    if tiret and (not pre or any(m == "" for m in morceaux)):
        raise ValueError(f"préversion mal formée : {v!r}")
    return nombres, morceaux


def _cmp(a, b):
    return (a > b) - (a < b)


def _cmp_pre(a, b):
    if not a and not b:
        return 0
    if not a:
        return 1
    if not b:
        return -1
    for x, y in zip(a, b):
        xn, yn = x.isdigit(), y.isdigit()
        if xn and yn:
            c = _cmp(int(x), int(y))
        elif xn:
            c = -1
        elif yn:
            c = 1
        else:
            c = _cmp(x, y)
        if c:
            return c
    return _cmp(len(a), len(b))


def comparer(a, b):
    """Compare deux versions : -1 si a < b, 0 si égales, 1 si a > b."""
    na, pa = _analyser(a)
    nb, pb = _analyser(b)
    return _cmp(na, nb) or _cmp_pre(pa, pb)
