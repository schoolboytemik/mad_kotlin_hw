#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
export LANG=C.UTF-8
first=01-kotlin-classes/app/src/main/java/com/example/kotlinclasshomework/kotlinClass
second=02-data-classes/app/src/main/java/com/example/dataclasshomework/dataclass
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT

kotlinc -version
java -version

# Компиляция исходных файлов обеих работ без Android SDK.
kotlinc "$first"/*.kt "$second"/*.kt -d "$work/homework.jar" -jvm-target 1.8
printf '\nКомпиляция обеих работ: OK\n'

printf '\nЗадание 1: вызов переопределенных методов\n'
actual=$(kotlin -classpath "$work/homework.jar" com.example.kotlinclasshomework.kotlinClass.ClassHomeworkKt)
expected=$'Иду домой после подготовки отчетов\nИду на обед после проверки SQL-запросов'
printf '%s\n' "$actual"
[[ "$actual" == "$expected" ]]
printf 'Проверка вывода: OK\n'

printf '\nЗадание 2: опыт строго больше 5 лет\n'
actual=$(kotlin -classpath "$work/homework.jar" com.example.dataclasshomework.dataclass.DataClassHomeworkKt)
printf '%s\n' "$actual"
[[ "$actual" == '[Николай, Кирилл]' ]]
printf 'Проверка вывода (опыт ровно 5 лет исключен): OK\n'

# Для проверки второй ветки меняется только порог во временной копии.
# Исходный файл в репозитории остается без изменений.
printf '\nЗадание 2: нет совпадений, порог 12 лет (временная копия)\n'
sed 's/getExperiencedTeacher(experience = 5, /getExperiencedTeacher(experience = 12, /' \
    "$second/DataClassHomework.kt" > "$work/DataClassHomework.kt"
kotlinc "$work/DataClassHomework.kt" "$second/Language.kt" "$second/Teacher.kt" -d "$work/no-match.jar" -jvm-target 1.8
actual=$(kotlin -classpath "$work/no-match.jar" com.example.dataclasshomework.dataclass.DataClassHomeworkKt)
printf '%s\n' "$actual"
[[ "$actual" == 'Учитель с таким опытом не найден' ]]
printf 'Проверка вывода: OK\n\nВсе проверки пройдены.\n'
