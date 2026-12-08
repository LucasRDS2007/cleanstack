import 'package:intl/intl.dart';

/// Funções utilitárias de uso geral (formatação, validação e helpers).
/// Tudo é estático — use direto: `Utils.brl(10)`, `Utils.isEmail(x)`.
class Utils {
  Utils._();

  // ---------------------------------------------------------------------------
  // Moeda
  // ---------------------------------------------------------------------------

  /// Formata um valor em Real: `R$ 1.234,50`.
  static String brl(num valor, {bool simbolo = true}) {
    final f = NumberFormat.currency(
      locale: 'pt_BR',
      symbol: simbolo ? r'R$' : '',
      decimalDigits: 2,
    );
    return f.format(valor).trim();
  }

  /// Número com separador de milhar br: `1.234.567`.
  static String numero(num valor, {int casas = 0}) {
    final padrao = casas > 0 ? '#,##0.${'0' * casas}' : '#,##0';
    return NumberFormat(padrao, 'pt_BR').format(valor);
  }

  /// Porcentagem. Passe a fração (0.15 → `15%`) ou use [jaEmPercentual] para 15.
  static String percentual(num valor, {int casas = 2, bool jaEmPercentual = false}) {
    final fracao = jaEmPercentual ? valor / 100 : valor;
    final padrao = casas > 0 ? '#,##0.${'0' * casas}%' : '#,##0%';
    return NumberFormat(padrao, 'pt_BR').format(fracao);
  }

  /// Converte moeda (`R$ 1.234,50`) em double, ou `null` se inválido.
  static double? parseBrl(String texto) {
    final limpo = texto
        .replaceAll(RegExp(r'[^\d,.-]'), '')
        .replaceAll('.', '')
        .replaceAll(',', '.');
    return double.tryParse(limpo);
  }

  // ---------------------------------------------------------------------------
  // Datas
  // ---------------------------------------------------------------------------

  /// Data `dd/MM/yyyy`.
  static String data(DateTime d) => DateFormat('dd/MM/yyyy', 'pt_BR').format(d);

  /// Data e hora `dd/MM/yyyy HH:mm`.
  static String dataHora(DateTime d) =>
      DateFormat('dd/MM/yyyy HH:mm', 'pt_BR').format(d);

  /// Hora `HH:mm`.
  static String hora(DateTime d) => DateFormat('HH:mm', 'pt_BR').format(d);

  /// Data com [padrao] livre do intl (ex.: `"EEEE, d 'de' MMMM"`).
  static String dataFmt(DateTime d, String padrao) =>
      DateFormat(padrao, 'pt_BR').format(d);

  /// Converte `dd/MM/yyyy` em DateTime, ou `null` se inválido.
  static DateTime? parseData(String texto) {
    try {
      return DateFormat('dd/MM/yyyy', 'pt_BR').parseStrict(texto.trim());
    } catch (_) {
      return null;
    }
  }

  /// Tempo relativo em pt ("há 5 minutos", "ontem", "em 2 dias").
  static String tempoRelativo(DateTime d, {DateTime? referencia}) {
    final agora = referencia ?? DateTime.now();
    final diff = agora.difference(d);
    final futuro = diff.isNegative;
    final s = diff.abs();

    String frase(int n, String unidade) {
      final plural = n == 1 ? unidade : '${unidade}s';
      return futuro ? 'em $n $plural' : 'há $n $plural';
    }

    if (s.inSeconds < 60) return futuro ? 'daqui a pouco' : 'agora mesmo';
    if (s.inMinutes < 60) return frase(s.inMinutes, 'minuto');
    if (s.inHours < 24) return frase(s.inHours, 'hora');
    if (s.inDays == 1) return futuro ? 'amanhã' : 'ontem';
    if (s.inDays < 30) return frase(s.inDays, 'dia');
    if (s.inDays < 365) return frase(s.inDays ~/ 30, 'mês').replaceAll('mêss', 'meses');
    return frase(s.inDays ~/ 365, 'ano');
  }

  /// Idade em anos a partir da data de nascimento.
  static int idade(DateTime nascimento, {DateTime? referencia}) {
    final hoje = referencia ?? DateTime.now();
    var anos = hoje.year - nascimento.year;
    final fezAniversario = hoje.month > nascimento.month ||
        (hoje.month == nascimento.month && hoje.day >= nascimento.day);
    if (!fezAniversario) anos--;
    return anos;
  }

  // ---------------------------------------------------------------------------
  // Documentos e contatos (BR) — formatação por máscara
  // ---------------------------------------------------------------------------

  /// Formata CPF: `000.000.000-00`. Aceita com ou sem máscara.
  static String cpf(String valor) {
    final d = _digitos(valor);
    return _mascara(d.substring(0, _min(11, d.length)), '###.###.###-##');
  }

  /// Formata CNPJ: `00.000.000/0000-00`.
  static String cnpj(String valor) {
    final d = _digitos(valor);
    return _mascara(d.substring(0, _min(14, d.length)), '##.###.###/####-##');
  }

  /// Formata CEP: `00000-000`.
  static String cep(String valor) {
    final d = _digitos(valor);
    return _mascara(d.substring(0, _min(8, d.length)), '#####-###');
  }

  /// Formata telefone br: celular `(11) 98765-4321` ou fixo `(11) 3333-4444`.
  static String telefone(String valor) {
    final d = _digitos(valor);
    if (d.length >= 11) return _mascara(d.substring(0, 11), '(##) #####-####');
    if (d.length == 10) return _mascara(d, '(##) ####-####');
    return valor;
  }

  // ---------------------------------------------------------------------------
  // Validações
  // ---------------------------------------------------------------------------

  /// Valida formato de e-mail (não garante entrega).
  static bool isEmail(String valor) {
    final re = RegExp(r'^[\w.+-]+@([\w-]+\.)+[\w-]{2,}$');
    return re.hasMatch(valor.trim());
  }

  /// Valida CPF, incluindo os dígitos verificadores.
  static bool isCpf(String valor) {
    final d = _digitos(valor);
    if (d.length != 11 || RegExp(r'^(\d)\1{10}$').hasMatch(d)) return false;
    for (var t = 9; t < 11; t++) {
      var soma = 0;
      for (var i = 0; i < t; i++) {
        soma += int.parse(d[i]) * (t + 1 - i);
      }
      var dv = (soma * 10) % 11;
      if (dv == 10) dv = 0;
      if (dv != int.parse(d[t])) return false;
    }
    return true;
  }

  /// Valida CNPJ, incluindo os dígitos verificadores.
  static bool isCnpj(String valor) {
    final d = _digitos(valor);
    if (d.length != 14 || RegExp(r'^(\d)\1{13}$').hasMatch(d)) return false;
    const pesos1 = [5, 4, 3, 2, 9, 8, 7, 6, 5, 4, 3, 2];
    const pesos2 = [6, 5, 4, 3, 2, 9, 8, 7, 6, 5, 4, 3, 2];
    int dv(List<int> pesos, int ate) {
      var soma = 0;
      for (var i = 0; i < ate; i++) {
        soma += int.parse(d[i]) * pesos[i];
      }
      final r = soma % 11;
      return r < 2 ? 0 : 11 - r;
    }

    return dv(pesos1, 12) == int.parse(d[12]) &&
        dv(pesos2, 13) == int.parse(d[13]);
  }

  // ---------------------------------------------------------------------------
  // Strings
  // ---------------------------------------------------------------------------

  /// Mantém apenas os dígitos: `(11) 98765-4321` → `11987654321`.
  static String somenteDigitos(String valor) => _digitos(valor);

  /// Primeira letra maiúscula, resto minúsculo: `JOÃO` → `João`.
  static String capitalize(String texto) {
    if (texto.isEmpty) return texto;
    return texto[0].toUpperCase() + texto.substring(1).toLowerCase();
  }

  /// Inicial maiúscula em cada palavra: `maria silva` → `Maria Silva`.
  static String titleCase(String texto) => texto
      .split(' ')
      .map((p) => p.isEmpty ? p : capitalize(p))
      .join(' ');

  /// Iniciais de um nome (até [max] letras), útil para avatares.
  static String iniciais(String nome, {int max = 2}) {
    final partes = nome.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty);
    if (partes.isEmpty) return '';
    final letras = partes.map((p) => p[0].toUpperCase()).toList();
    final selec = letras.length <= max
        ? letras
        : [letras.first, letras.last];
    return selec.take(max).join();
  }

  /// Corta o texto em [max] caracteres, com reticências.
  static String truncar(String texto, int max, {String sufixo = '…'}) {
    if (texto.length <= max) return texto;
    return texto.substring(0, max).trimRight() + sufixo;
  }

  /// Gera um slug para URLs: `Olá, Mundo!` → `ola-mundo`.
  static String slug(String texto) {
    const com = 'àáâãäçèéêëìíîïñòóôõöùúûüýÿ';
    const sem = 'aaaaaceeeeiiiinooooouuuuyy';
    var s = texto.toLowerCase();
    for (var i = 0; i < com.length; i++) {
      s = s.replaceAll(com[i], sem[i]);
    }
    return s
        .replaceAll(RegExp(r'[^a-z0-9]+'), '-')
        .replaceAll(RegExp(r'^-+|-+$'), '');
  }

  // ---------------------------------------------------------------------------
  // Helpers privados
  // ---------------------------------------------------------------------------

  static String _digitos(String v) => v.replaceAll(RegExp(r'\D'), '');

  static int _min(int a, int b) => a < b ? a : b;

  /// Aplica máscara onde cada `#` vira um dígito de [valor].
  static String _mascara(String valor, String mascara) {
    final b = StringBuffer();
    var i = 0;
    for (final c in mascara.split('')) {
      if (i >= valor.length) break;
      if (c == '#') {
        b.write(valor[i]);
        i++;
      } else {
        b.write(c);
      }
    }
    return b.toString();
  }
}
