import argparse
import sys

from labkit.csvlog import lire_mesures
from labkit.format import fmt_vitesse


def main(argv=None):
    p = argparse.ArgumentParser(prog="labkit")
    sous = p.add_subparsers(dest="commande", required=True)
    r = sous.add_parser("resume", help="résumé d'un fichier de mesures")
    r.add_argument("fichier")
    r.add_argument("--tri", choices=["modele", "vitesse", "memoire"], default="modele")
    r.add_argument("--desc", action="store_true")
    args = p.parse_args(argv)
    mesures = sorted(lire_mesures(args.fichier), key=lambda m: m[args.tri], reverse=args.desc)
    for m in mesures:
        print(f"{m['modele']}\t{fmt_vitesse(m['vitesse'])}\t{m['memoire']} Go")
    return 0


if __name__ == "__main__":
    sys.exit(main())
