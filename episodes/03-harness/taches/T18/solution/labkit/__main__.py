import argparse
import sys

from labkit.csvlog import lire_mesures
from labkit.format import formater_vitesse


def main(argv=None):
    p = argparse.ArgumentParser(prog="labkit")
    sous = p.add_subparsers(dest="commande", required=True)
    r = sous.add_parser("resume", help="résumé d'un fichier de mesures")
    r.add_argument("fichier")
    args = p.parse_args(argv)
    mesures = sorted(lire_mesures(args.fichier), key=lambda m: m["modele"])
    for m in mesures:
        print(f"{m['modele']}\t{formater_vitesse(m['vitesse'])}\t{m['memoire']} Go")
    return 0


if __name__ == "__main__":
    sys.exit(main())
