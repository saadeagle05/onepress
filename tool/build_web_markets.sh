#!/bin/sh
# Builds the website for both markets into build/web, ready for
# `firebase deploy --only hosting`.
#
# One address, two shops: Firebase Hosting looks at the visitor's country
# (from their IP address) and serves
#   - the East Africa shop to visitors in Africa,
#   - the Türkiye shop to everyone else.
#
# How: the two builds differ only in the compiled program: main.dart.js and
# its main.dart.js_N.part.js pieces. The Türkiye build is the site itself;
# the East Africa program is copied into build/web/by-country/ALL_<country>/,
# which firebase.json names as the "i18n" folder. Hosting serves a file from
# there, when the visitor's country has one, instead of the file at the same
# path in the site.
#
# Run from the project folder:   sh tool/build_web_markets.sh
# Extra arguments go to both builds, for example --dart-define=CONTACT_EMAIL=…
#
# To see the other shop from where you are, set a cookie in the browser
# console and reload:   document.cookie = "firebase-country-override=ke"
# (and "firebase-country-override=tr" to go back).
set -eu

# Countries that get the East Africa shop: all of Africa (ISO 3166 codes,
# lower case). Remove a code here to give that country the Türkiye shop.
AFRICA="dz ao bj bw bf bi cv cm cf td km cg cd ci dj eg gq er sz et ga gm gh
gn gw ke ls lr ly mg mw ml mr mu ma mz na ne ng rw st sn sc sl so za ss sd tz
tg tn ug zm zw re yt sh eh"

EAST_AFRICA_OUT=build/web_east_africa

flutter build web --release "$@"
flutter build web --release --dart-define=MARKET=eastAfrica "$@" -o "$EAST_AFRICA_OUT"

# The trick only works while the program is all that differs. (Files that
# are only in build/web are leftovers of older builds, and
# flutter_bootstrap.js lists the same engine files in both.)
different=$(diff -rq build/web "$EAST_AFRICA_OUT" \
  -x 'main.dart.js*' -x .last_build_id -x flutter_bootstrap.js -x by-country \
  | grep -v '^Only in build/web' || true)
if [ -n "$different" ]; then
  echo "The two builds differ in more than the program files:" >&2
  echo "$different" >&2
  exit 1
fi

rm -rf build/web/by-country
for country in $AFRICA; do
  mkdir -p "build/web/by-country/ALL_$country"
  for file in "$EAST_AFRICA_OUT"/main.dart.js*; do
    # A hard link where possible: 58 copies of the program are large.
    ln -f "$file" "build/web/by-country/ALL_$country/" 2>/dev/null ||
      cp "$file" "build/web/by-country/ALL_$country/"
  done
done

echo "Built build/web: Türkiye shop, plus the East Africa shop for $(echo $AFRICA | wc -w | tr -d ' ') countries."
