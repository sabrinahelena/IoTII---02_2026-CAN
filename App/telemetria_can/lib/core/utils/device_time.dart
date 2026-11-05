/// O firmware grava o horário em UTC-3 fixo (Brasília). As telas usam o mesmo
/// fuso, pra mostrar a mesma hora e os mesmos dias em qualquer celular.
const _deviceUtcOffset = Duration(hours: -3);

const _pushKeyChars = '-0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ_abcdefghijklmnopqrstuvwxyz';
const _pushKeyTimeLength = 8;

/// Converte um instante em UTC para o "relógio" de Brasília. O resultado só
/// serve para exibir ou ler dia/hora (ex: com DateFormat).
DateTime toDeviceTime(DateTime utc) => utc.toUtc().add(_deviceUtcOffset);

/// Dia atual em Brasília (hora zerada).
DateTime deviceToday() {
  final now = toDeviceTime(DateTime.now());
  return DateTime.utc(now.year, now.month, now.day);
}

/// Instante em UTC em que começa o dia informado (só ano/mês/dia são usados).
DateTime deviceDayStartUtc(DateTime day) {
  return DateTime.utc(day.year, day.month, day.day).subtract(_deviceUtcOffset);
}

/// Início de uma chave de push do Firebase correspondente a esse instante.
/// As chaves começam pelo horário de criação em milissegundos, então ficam em
/// ordem cronológica e permitem buscar um intervalo de datas.
String pushKeyPrefix(DateTime time) {
  var ms = time.millisecondsSinceEpoch;
  final chars = List.filled(_pushKeyTimeLength, '');
  for (var i = _pushKeyTimeLength - 1; i >= 0; i--) {
    chars[i] = _pushKeyChars[ms % 64];
    ms ~/= 64;
  }
  return chars.join();
}

/// Horário de criação gravado na chave de push. Null se a chave não tiver esse
/// formato.
DateTime? pushKeyTime(String key) {
  if (key.length < _pushKeyTimeLength) return null;
  var ms = 0;
  for (var i = 0; i < _pushKeyTimeLength; i++) {
    final value = _pushKeyChars.indexOf(key[i]);
    if (value < 0) return null;
    ms = ms * 64 + value;
  }
  return DateTime.fromMillisecondsSinceEpoch(ms, isUtc: true);
}
