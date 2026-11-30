import 'package:swords_and_magic/names.dart';
import 'package:test/test.dart';

void main() {
  test('введённое имя сохраняется без пробелов по краям', () {
    final name = heroName('  Мира  ', generate: () => fail('Лишний вызов'));
    expect(name, 'Мира');
  });

  test('для пустого имени генератор вызывается один раз', () {
    var calls = 0;
    final name = heroName(
      '   ',
      generate: () {
        calls++;
        return 'Ada';
      },
    );
    expect(name, 'Ada');
    expect(calls, 1);
  });
}
