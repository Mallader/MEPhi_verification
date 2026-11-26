# Проверка data_comparator в Xcelium

Для запуска под Linux нужны Xcelium с лицензией, `xrun` в `PATH`, GNU Make, `sh`, `awk` и GNU Coreutils. По умолчанию используется UVM `CDNS-1.1d`.

```sh
make             # все четыре теста
make smoke       # только базовый тест
make coverage    # прогон тестов и отчёт coverage.txt (требуется imc)
```

`make regression` также запускает все четыре теста. Для текущего RTL ожидается `PASS` у базового теста и `FAIL` у трёх сценарных тестов из-за ошибок `CMP_VALID`. Ожидаемый код возврата Make — `0` для базового теста и `2` для регрессии.

Каталог по строке `Results:`. По умолчанию это `/tmp/mephi-xcelium.*`. В нём лежат журналы `<тест>.log` со счётчиками `UVM_ERROR` и `UVM_FATAL` и базы `.ucd` в `cov_work/scope/`. Свой каталог можно задать через `RESULTS=/абсолютный/путь`.

`make coverage` запускает тесты заново и сохраняет `coverage.txt` в каталоге этого прогона.

## Проблема с моей виртуалкой

Если при сборке `_sv_export.so` линковщик сообщает `unrecognized relocation (0x2a)` для `crti.o`, надо запустить Make через `bwrap` из корня проекта. Команда подставляет системный `ld` на время прогона. На этой конфигурации базовый тест прошёл со следующей командой.

```sh
bwrap --dev-bind / / \
  --ro-bind /usr/bin/ld /eda/cadence/XCELIUM1803/tools.lnx86/cdsgcc/gcc/4.8/install/bin/ld \
  -- make smoke
```

Для запуска всех тестов заменить в последней строке `make smoke` на `make regression`.
