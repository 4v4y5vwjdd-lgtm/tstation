:: import_sorter @ https://pub.dev/packages/import_sorter
:: sort import statements for all .dart file under lib and test folder

@ECHO OFF

cd .. && flutter pub run import_sorter:main lib\/* test\/* --no-comments && pause