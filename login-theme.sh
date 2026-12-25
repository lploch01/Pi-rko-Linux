#!/bin/bash
set -eu
# Retain Breeze's account, keyboard and session controls. Keep the form visible.
s=/usr/share/sddm/themes/piorko
mkdir -p "$s"
cp -a /usr/share/sddm/themes/breeze/. "$s/"
sed -i 's/^Theme-Id=.*/Theme-Id=piorko/;s/^Name=.*/Name=Piórko/' "$s/metadata.desktop"
sed -i 's|^background=.*|background=/usr/share/wallpapers/Next/contents/images/2688x1512.png|' "$s/theme.conf"
sed -i 's/loginScreenRoot.uiVisible = false;/loginScreenRoot.uiVisible = true;/' "$s/Main.qml"
# Soft focus even on software-rendered displays, without modifying the PNG.
sed -i 's/sourceSize.width: parent.width/sourceSize.width: 64/;s/sourceSize.height: parent.height/sourceSize.height: 36/; /    states: \[/i\    Rectangle { anchors.fill: parent; color: "#55061426" }' "$s/Background.qml"
grep -q 'sourceSize.width: 64' "$s/Background.qml"
