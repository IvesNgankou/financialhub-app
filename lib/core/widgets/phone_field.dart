import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class CountryCode {
  final String name;
  final String dialCode;
  final String flag;
  const CountryCode(this.name, this.dialCode, this.flag);
}

const List<CountryCode> kCountryCodes = [
  CountryCode('Cameroun', '+237', '🇨🇲'),
  CountryCode("Côte d'Ivoire", '+225', '🇨🇮'),
  CountryCode('Sénégal', '+221', '🇸🇳'),
  CountryCode('Gabon', '+241', '🇬🇦'),
  CountryCode('Bénin', '+229', '🇧🇯'),
  CountryCode('Togo', '+228', '🇹🇬'),
  CountryCode('Tchad', '+235', '🇹🇩'),
  CountryCode('RD Congo', '+243', '🇨🇩'),
  CountryCode('Congo', '+242', '🇨🇬'),
  CountryCode('Mali', '+223', '🇲🇱'),
  CountryCode('Burkina Faso', '+226', '🇧🇫'),
  CountryCode('Niger', '+227', '🇳🇪'),
  CountryCode('Nigéria', '+234', '🇳🇬'),
  CountryCode('Maroc', '+212', '🇲🇦'),
  CountryCode('Algérie', '+213', '🇩🇿'),
  CountryCode('Tunisie', '+216', '🇹🇳'),
  CountryCode('Libye', '+218', '🇱🇾'),
  CountryCode('Égypte', '+20', '🇪🇬'),
  CountryCode('Mauritanie', '+222', '🇲🇷'),
  CountryCode('Guinée', '+224', '🇬🇳'),
  CountryCode('Guinée-Bissau', '+245', '🇬🇼'),
  CountryCode('Sierra Leone', '+232', '🇸🇱'),
  CountryCode('Libéria', '+231', '🇱🇷'),
  CountryCode('Ghana', '+233', '🇬🇭'),
  CountryCode('Cap-Vert', '+238', '🇨🇻'),
  CountryCode('Angola', '+244', '🇦🇴'),
  CountryCode('Zambie', '+260', '🇿🇲'),
  CountryCode('Zimbabwe', '+263', '🇿🇼'),
  CountryCode('Namibie', '+264', '🇳🇦'),
  CountryCode('Botswana', '+267', '🇧🇼'),
  CountryCode('Afrique du Sud', '+27', '🇿🇦'),
  CountryCode('Mozambique', '+258', '🇲🇿'),
  CountryCode('Madagascar', '+261', '🇲🇬'),
  CountryCode('Comores', '+269', '🇰🇲'),
  CountryCode('Maurice', '+230', '🇲🇺'),
  CountryCode('Seychelles', '+248', '🇸🇨'),
  CountryCode('Kenya', '+254', '🇰🇪'),
  CountryCode('Ouganda', '+256', '🇺🇬'),
  CountryCode('Tanzanie', '+255', '🇹🇿'),
  CountryCode('Rwanda', '+250', '🇷🇼'),
  CountryCode('Burundi', '+257', '🇧🇮'),
  CountryCode('Éthiopie', '+251', '🇪🇹'),
  CountryCode('Somalie', '+252', '🇸🇴'),
  CountryCode('Djibouti', '+253', '🇩🇯'),
  CountryCode('Érythrée', '+291', '🇪🇷'),
  CountryCode('Soudan', '+249', '🇸🇩'),
  CountryCode('Soudan du Sud', '+211', '🇸🇸'),
  CountryCode('France', '+33', '🇫🇷'),
  CountryCode('Belgique', '+32', '🇧🇪'),
  CountryCode('Suisse', '+41', '🇨🇭'),
  CountryCode('Luxembourg', '+352', '🇱🇺'),
  CountryCode('Allemagne', '+49', '🇩🇪'),
  CountryCode('Espagne', '+34', '🇪🇸'),
  CountryCode('Portugal', '+351', '🇵🇹'),
  CountryCode('Italie', '+39', '🇮🇹'),
  CountryCode('Pays-Bas', '+31', '🇳🇱'),
  CountryCode('Autriche', '+43', '🇦🇹'),
  CountryCode('Irlande', '+353', '🇮🇪'),
  CountryCode('Danemark', '+45', '🇩🇰'),
  CountryCode('Norvège', '+47', '🇳🇴'),
  CountryCode('Suède', '+46', '🇸🇪'),
  CountryCode('Finlande', '+358', '🇫🇮'),
  CountryCode('Pologne', '+48', '🇵🇱'),
  CountryCode('Grèce', '+30', '🇬🇷'),
  CountryCode('Turquie', '+90', '🇹🇷'),
  CountryCode('Ukraine', '+380', '🇺🇦'),
  CountryCode('Roumanie', '+40', '🇷🇴'),
  CountryCode('Canada', '+1', '🇨🇦'),
  CountryCode('États-Unis', '+1', '🇺🇸'),
  CountryCode('Mexique', '+52', '🇲🇽'),
  CountryCode('Brésil', '+55', '🇧🇷'),
  CountryCode('Argentine', '+54', '🇦🇷'),
  CountryCode('Chili', '+56', '🇨🇱'),
  CountryCode('Colombie', '+57', '🇨🇴'),
  CountryCode('Pérou', '+51', '🇵🇪'),
  CountryCode('Royaume-Uni', '+44', '🇬🇧'),
  CountryCode('Irlande', '+353', '🇮🇪'),
  CountryCode('Russie', '+7', '🇷🇺'),
  CountryCode('Chine', '+86', '🇨🇳'),
  CountryCode('Japon', '+81', '🇯🇵'),
  CountryCode('Corée du Sud', '+82', '🇰🇷'),
  CountryCode('Inde', '+91', '🇮🇳'),
  CountryCode('Pakistan', '+92', '🇵🇰'),
  CountryCode('Bangladesh', '+880', '🇧🇩'),
  CountryCode('Sri Lanka', '+94', '🇱🇰'),
  CountryCode('Népal', '+977', '🇳🇵'),
  CountryCode('Thaïlande', '+66', '🇹🇭'),
  CountryCode('Vietnam', '+84', '🇻🇳'),
  CountryCode('Malaisie', '+60', '🇲🇾'),
  CountryCode('Singapour', '+65', '🇸🇬'),
  CountryCode('Indonésie', '+62', '🇮🇩'),
  CountryCode('Philippines', '+63', '🇵🇭'),
  CountryCode('Arabie saoudite', '+966', '🇸🇦'),
  CountryCode('Émirats arabes unis', '+971', '🇦🇪'),
  CountryCode('Qatar', '+974', '🇶🇦'),
  CountryCode('Koweït', '+965', '🇰🇼'),
  CountryCode('Bahreïn', '+973', '🇧🇭'),
  CountryCode('Oman', '+968', '🇴🇲'),
  CountryCode('Jordanie', '+962', '🇯🇴'),
  CountryCode('Liban', '+961', '🇱🇧'),
  CountryCode('Israël', '+972', '🇮🇱'),
  CountryCode('Australie', '+61', '🇦🇺'),
  CountryCode('Nouvelle-Zélande', '+64', '🇳🇿'),
  CountryCode('Fidji', '+679', '🇫🇯'),
  CountryCode('Papouasie-Nouvelle-Guinée', '+675', '🇵🇬'),
];

class PhoneField extends StatefulWidget {
  final String label;
  final TextEditingController controller;
  final String? Function(String?)? validator;
  final ValueChanged<String>? onSubmitted;
  final ValueChanged<String>? onChanged;

  const PhoneField({
    super.key,
    required this.label,
    required this.controller,
    this.validator,
    this.onSubmitted,
    this.onChanged,
  });

  @override
  State<PhoneField> createState() => _PhoneFieldState();
}

class _PhoneFieldState extends State<PhoneField> {
  CountryCode _selected = kCountryCodes.first;
  final _focusNode = FocusNode();
  bool _focused = false;

  @override
  void initState() {
    super.initState();
    _focusNode
        .addListener(() => setState(() => _focused = _focusNode.hasFocus));
  }

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  void _notify() =>
      widget.onChanged?.call('${_selected.dialCode}${widget.controller.text}');

  Future<void> _pickCountry() async {
    final query = TextEditingController();
    final selected = await showModalBottomSheet<CountryCode>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) {
        return StatefulBuilder(builder: (context, setModalState) {
          final filtered = kCountryCodes
              .where((c) =>
                  c.name.toLowerCase().contains(query.text.toLowerCase()) ||
                  c.dialCode.contains(query.text))
              .toList();
          return Padding(
            padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom),
            child: SizedBox(
              height: MediaQuery.of(context).size.height * 0.6,
              child: Column(
                children: [
                  const SizedBox(height: 12),
                  Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                          color: Colors.grey.shade300,
                          borderRadius: BorderRadius.circular(4))),
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: TextField(
                      controller: query,
                      autofocus: true,
                      onChanged: (_) => setModalState(() {}),
                      decoration: const InputDecoration(
                          hintText: 'Rechercher un pays...',
                          prefixIcon: Icon(Icons.search_rounded)),
                    ),
                  ),
                  Expanded(
                    child: ListView.builder(
                      itemCount: filtered.length,
                      itemBuilder: (context, i) {
                        final c = filtered[i];
                        return ListTile(
                          leading: Text(c.flag,
                              style: const TextStyle(fontSize: 22)),
                          title: Text(c.name),
                          trailing: Text(c.dialCode,
                              style:
                                  const TextStyle(fontWeight: FontWeight.w600)),
                          onTap: () => Navigator.of(context).pop(c),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          );
        });
      },
    );
    if (selected != null) {
      setState(() => _selected = selected);
      _notify();
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AnimatedDefaultTextStyle(
          duration: const Duration(milliseconds: 180),
          style: TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w600,
              color: _focused ? scheme.primary : scheme.onSurfaceVariant),
          child: Text(widget.label),
        ),
        const SizedBox(height: 8),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            InkWell(
              onTap: _pickCountry,
              borderRadius: BorderRadius.circular(12),
              child: Container(
                height: 52,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                    color: scheme.surfaceContainerHighest.withOpacity(0.4),
                    borderRadius: BorderRadius.circular(12)),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(_selected.flag, style: const TextStyle(fontSize: 18)),
                    const SizedBox(width: 6),
                    Text(_selected.dialCode,
                        style: const TextStyle(
                            fontWeight: FontWeight.w600, fontSize: 13.5)),
                    const SizedBox(width: 2),
                    Icon(Icons.keyboard_arrow_down_rounded,
                        size: 18, color: scheme.outline),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: TextFormField(
                controller: widget.controller,
                focusNode: _focusNode,
                validator: widget.validator ??
                    (v) {
                      if (v == null || v.isEmpty) return 'Champ requis';
                      if (v.length != 9)
                        return 'Le numéro doit contenir 9 chiffres';
                      return null;
                    },
                keyboardType: TextInputType.phone,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(9)
                ],
                onChanged: (_) => _notify(),
                onFieldSubmitted: widget.onSubmitted ??
                    (_) => FocusScope.of(context).nextFocus(),
                style: const TextStyle(fontSize: 14.5),
                decoration: const InputDecoration(hintText: '6XX XXX XXX'),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
