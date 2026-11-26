#!/bin/zsh
# Empaqueta el mod en cyberdoom.pk3
D="${0:A:h}"
cd "$D/mod" && rm -f "$D/cyberdoom.pk3" && zip -qr "$D/cyberdoom.pk3" . -x '.*' && echo "OK -> $D/cyberdoom.pk3"
