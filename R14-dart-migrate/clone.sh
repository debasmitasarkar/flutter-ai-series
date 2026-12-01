#!/bin/zsh
# Clones the six packages at the commits used in the article into ./src
set -e
cd "$(dirname "$0")"; mkdir -p src; cd src
clone() { git clone -q https://github.com/$1.git $2 && git -C $2 checkout -q $3; }
clone felangel/equatable equatable 8329906
clone flutter-it/get_it get_it f4c447f
clone Daegalus/dart-uuid dart-uuid bf552fb
clone SandroMaglione/fpdart fpdart 27e0576
clone ReactiveX/rxdart rxdart d1f3ba6
clone felangel/mocktail mocktail d6a96e1
