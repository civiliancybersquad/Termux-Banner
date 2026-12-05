#!/data/data/com.termux/files/usr/bin/bash

echo -e "\e[1;33m[+] Installing required packages & fonts...\e[0m"

# curl ভাঙা থাকলে (libcurl/openssl mismatch) প্যাকেজ আপগ্রেড করে ঠিক করা
if ! curl --version >/dev/null 2>&1; then
    echo -e "\e[1;33m[!] curl কাজ করছে না — প্যাকেজ আপগ্রেড করে ঠিক করা হচ্ছে...\e[0m"
    # mirror সিলেক্ট করা না থাকলে ডিফল্ট mirror বসানো
    if [ ! -s $PREFIX/etc/apt/sources.list ]; then
        echo "deb https://packages.termux.dev/apt/termux-main stable main" > $PREFIX/etc/apt/sources.list
    fi
    apt update -y && apt full-upgrade -y
fi

pkg update -y
pkg install figlet toilet ruby curl ncurses-utils -y
gem install lolcat

# ব্যানার ফন্ট — figlet-এর সাথে থাকা ডিফল্ট ফন্ট, ডাউনলোড লাগে না
FIGLET_FONT="slant"

clear
echo -e "\e[1;32m=================================================\e[0m"
echo -e "\e[1;36m      TERMUX PRO BANNER & PROMPT INSTALLER       \e[0m"
echo -e "\e[1;32m=================================================\e[0m"
read -p "Enter Main Banner Name: " bname
read -p "Enter Bottom-Right Tag: " tagname
read -p "Enter Prompt Prefix: " p_prefix

bname=${bname:-MYNAME}
tagname=${tagname:-V1.0}
p_prefix=${p_prefix:-USER}

chsh -s bash
rm -rf $PREFIX/etc/motd ~/.bashrc ~/.zshrc

cat << 'INNER_EOF' > $PREFIX/etc/bash.bashrc
shopt -s histappend
shopt -s histverify
export HISTCONTROL=ignoreboth
INNER_EOF

echo "BNAME=\"$bname\"" >> $PREFIX/etc/bash.bashrc
echo "TAGNAME=\"$tagname\"" >> $PREFIX/etc/bash.bashrc
echo "PPREFIX=\"$p_prefix\"" >> $PREFIX/etc/bash.bashrc
echo "FIGLET_FONT=\"$FIGLET_FONT\"" >> $PREFIX/etc/bash.bashrc

cat << 'INNER_EOF' >> $PREFIX/etc/bash.bashrc

clear
DISK_INFO=$(df -h /data | awk 'NR==2 {print "Disk usage: " $5 " | U" $3 " of T" $2}')

# স্ক্রিনের চওড়া অনুযায়ী বক্সের সাইজ (সর্বোচ্চ 58, সর্বনিম্ন 30)
TERM_W=$(tput cols 2>/dev/null || echo 58)
WIDTH=$((TERM_W - 2))
[ "$WIDTH" -gt 58 ] && WIDTH=58
[ "$WIDTH" -lt 30 ] && WIDTH=30

# উপরের হেডার ও বর্ডার
printf "\e[1;33m%*s\e[0m\n" $(((${#DISK_INFO}+$WIDTH)/2)) "[💾] $DISK_INFO"
echo -e "\e[1;32m┌$(printf '─%.0s' $(seq 1 $WIDTH))┐\e[0m"

# বক্সের ভেতর মাল্টিকালার ব্যানার (figlet + lolcat)
# ফন্ট ফাইল না থাকলে ডিফল্ট ফন্টে ফলব্যাক
[ ! -s "$PREFIX/share/figlet/$FIGLET_FONT.flf" ] && FIGLET_FONT="standard"
figlet -f "$FIGLET_FONT" -w $WIDTH -c "$BNAME" | lolcat -f -p 1.2 -F 0.3

# নিচের বর্ডার ও ট্যাগলাইন
echo -e "\e[1;32m└$(printf '─%.0s' $(seq 1 $WIDTH))┘\e[0m"
printf "\e[1;36m%*s\e[0m\n" $WIDTH "[回] $TAGNAME"

# তারিখ ও সময় বার
DATE_STR=$(date +"[📅] %I:%M:%S - %p | %Y-%b-%a - %d")
echo -e "\e[1;33m$DATE_STR\e[0m\n"

# কাস্টম ডাবল-লাইন প্রম্পট
set_prompt() {
    local TIME_NOW=$(date +"%I:%M:%S - %p")
    local DIR_NAME=$(basename "$PWD")
    [ "$PWD" = "$HOME" ] && DIR_NAME="~/$BNAME" || DIR_NAME="~/$DIR_NAME"
    
    
    PS1="\[\e[1;32m\]┌─[\[\e[1;36m\]${PPREFIX}\[\e[1;31m\]@\[\e[1;37m\]${BNAME}\[\e[1;32m\]]-[\[\e[1;33m\]${DIR_NAME}\[\e[1;32m\]]\n\[\e[1;32m\]└───\[\e[1;36m\]>>> 
\[\e[0m\]"
    echo -ne "\e[s\e[999C\e[22D\e[1;36m[🕒] ${TIME_NOW}\e[u"
}
PROMPT_COMMAND=set_prompt
INNER_EOF

echo -e "\n\e[1;32m[✔] Setup Complete! Restart Termux now.\e[0m"
