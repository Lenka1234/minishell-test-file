#!/bin/bash

echo "********************************************************************************"
make || exit 1

echo "bash: SHLVL is $SHLVL"

# ----------------------------- ECHO Tests -----------------------------
./minishell << EOF
echo Hello world
echo -n "no newline"
echo
echo -n -n -n "works?"
echo -x "invalid option"
EOF
printf "exit code: $? (expected: 0 even for -x, like bash)\n\n"

# ----------------------------- CD Tests -----------------------------
./minishell << EOF
pwd
cd ..
pwd
cd "$(pwd)/finalplease"
pwd
cd /tmp
pwd
cd /does_not_exist
cd
unset HOME
cd
unset OLDPWD
cd -
EOF
printf "exit code: $? (expected: 0 for valid cd, 1 for invalid path or missing vars)\n\n"

# ----------------------------- PWD Tests -----------------------------
./minishell << EOF
pwd
pwd -x
pwd arg
EOF
printf "exit code: $? (expected: 0 for valid pwd, 1 or 2 if unsupported args handled strictly)\n\n"

# ----------------------------- EXPORT Tests -----------------------------
./minishell << EOF
export
export VAR1=ok
export VAR_2=""
export 3VAR=bad
export V@R=bad
export =fail
export VAR3=ok VAR=also_ok
export AB?C=bad
env | grep VAR
EOF
printf "exit code: $? (expected: 0, but 1 if invalid identifiers handled strictly)\n\n"

# ----------------------------- UNSET Tests -----------------------------
./minishell << EOF
export TO_BE_REMOVED=42
unset TO_BE_REMOVED
unset
unset 123
unset V@R
env | grep TO_BE_REMOVED
EOF
printf "exit code: $? (expected: 0 or 1 for invalid identifiers)\n\n"

# ----------------------------- ENV Tests -----------------------------
./minishell << EOF
env
env ARG
env -i
EOF
printf "exit code: $? (expected: 0 for env, 127 or error message for arguments)\n\n"

# ----------------------------- EXIT Tests -----------------------------
./minishell << EOF
exit
EOF
printf "exit code: $? (expected: 0)\n\n"

./minishell << EOF
exit 42
EOF
printf "exit code: $? (expected: 42)\n\n"

./minishell << EOF
exit a
EOF
printf "exit code: $? (expected: 2, numeric argument required)\n\n"

./minishell << EOF
exit 1 2
EOF
printf "exit code: $? (expected: 1, too many arguments)\n\n"

./minishell << EOF
exit a b
EOF
printf "exit code: $? (expected: 2, numeric argument required)\n\n"

# ----------------------------- Basic Echo and Variable Expansion -----------------------------
./minishell << EOF
echo \$SHLVL
echo \$SHELL
echo abc
echo
    echo    a       b  c
e"ch"o abc''
echo "a
echo -n 'do you like my '
echo -nnnnnnnn 'do you still like my '
echo "\$USER"
echo '\$USER'
echo \$SABARABADA
echo \$
mecho
EOF
printf "exit code: $? (expected: 0 or 127 for 'mecho')\n\n"

# ----------------------------- Redirection & Pipes -----------------------------
./minishell << EOF
ls -l | grep drwx | wc -l
cat < nofile
< Makefile cat | grep rm > xfile
cat xfile
echo "This line doesn't want to vanish but it will =(" >> xfile
cat xfile
< Makefile cat | grep rm > xfile
cat xfile
EOF
printf "exit code: $? (expected: 0, but 1 or >0 if file missing)\n\n"

# ----------------------------- Syntax Errors -----------------------------
./minishell << EOF
ls | |
cat <
ls -z
EOF
printf "exit code: $? (expected: 2 for syntax error, 127 for invalid option)\n\n"

# ----------------------------- \$? and Exit Status -----------------------------
./minishell << EOF
echo "\$?"
false
echo "\$?"
true
echo "\$?"
EOF
printf "exit code: $? (expected: 0)\n\n"

# ----------------------------- Export / Unset Tests -----------------------------
./minishell << EOF
export > export.txt
export ABC=def
export lalala
export GHI=
export AB?C=doesnt_work
unset AB
unset ABCD
env > env_with_ABC.txt
EOF
printf "exit code: $? (expected: 0 or 1 if invalid export key fails)\n\n"

# ----------------------------- cd Tests -----------------------------
./minishell << EOF
cd blabla
cd tests/
pwd
cd ..
pwd
cd ~
pwd
cd -
pwd
unset HOME
cd
unset OLDPWD PATH
cd -
ls
env > env_without_PATH1.txt
EOF
printf "exit code: $? (expected: 0 or 1 for bad cd)\n\n"

# ----------------------------- Here Document -----------------------------
./minishell << EOF
cat << END
abc
def
END
EOF
printf "exit code: $? (expected: 0)\n\n"

# ----------------------------- Exit with Status & Arguments -----------------------------
./minishell << EOF
exit 42
EOF
printf "exit code: $? (expected: 42)\n\n"

./minishell << EOF
exit 1 a
EOF
printf "exit code: $? (expected: 1, and error message: 'exit: too many arguments')\n\n"

./minishell << EOF
exit a 1
EOF
printf "exit code: $? (expected: 2, and error message: 'exit: numeric argument required')\n\n"

# ----------------------------- PATH is Unset -----------------------------
unset PATH
./minishell << EOF
echo "Someone just unset the PATH in Bash, so system commands won't work"
printf "REALLY?\n"
echo TOLD YOU!
env > env_without_PATH2.txt
EOF
printf "exit code: $? (expected: 0 or 127 if printf fails)\n\n"

# ----------------------------- Multiple Command Separators -----------------------------
./minishell << EOF
echo first ; echo second ; ; echo invalid
echo "done"
EOF
printf "exit code: $? (expected: 2 for syntax error)\n\n"

export PATH="/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/bin:/sbin"

echo "[Test] Builtin from PATH"
echo OK | cat

echo "[Test] Relative script"
echo -e '#!/bin/bash\necho RELATIVE OK' > ./rel.sh
chmod +x ./rel.sh
./rel.sh

echo "[Test] Absolute path"
/bin/echo ABSOLUTE OK

echo "[Test] PATH update"
cd /tmp
echo -e '#!/bin/bash\necho PATH OK' > test_path.sh
chmod +x test_path.sh
PATH=.:$PATH
test_path.sh

echo "[Test] Unset PATH"
unset PATH
ls
echo "Status: $?"

echo "[Test] Missing command"
idontexist
echo "Status: $?"

echo "********************************************************************************"