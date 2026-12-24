import 'package:flutter/material.dart';

class RandomizerDropBox extends StatefulWidget {
  const RandomizerDropBox({
    super.key,
    this.onChanged,
  });

  final ValueChanged<List<String>>? onChanged;

  @override
  State<RandomizerDropBox> createState() => _RandomizerDropBoxState();
}

class _RandomizerDropBoxState extends State<RandomizerDropBox> {
  bool _isExpanded = false;

  final List<String> _options = [
    'Library',
    'Podium',
    'Main list',
    'Potential list',
    'Phantom list',
  ];

  final Set<String> _selectedValues = {'Library'};

  void _toggleOption(String option) {
    setState(() {
      if (_selectedValues.contains(option)) {
        _selectedValues.remove(option);
      } else {
        _selectedValues.add(option);
      }
    });

    widget.onChanged?.call(_selectedValues.toList());
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: const Color(0xFFD6D6D6),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: const Color(0xFF171717),
          width: 2,
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          GestureDetector(
            onTap: () {
              setState(() {
                _isExpanded = !_isExpanded;
              });
            },
            child: Container(
              height: 55,
              padding: const EdgeInsets.symmetric(horizontal: 10),
              decoration: BoxDecoration(
                color: const Color(0xFFD6D6D6),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: const Color(0xFF171717),
                  width: 1.5,
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      _selectedValues.isEmpty
                          ? 'Select lists'
                          : 'Selected: ${_selectedValues.length}',
                      style: const TextStyle(
                        fontFamily: 'JosefinSans',
                        fontSize: 30,
                        color: Colors.black,
                      ),
                    ),
                  ),
                  Icon(
                    _isExpanded
                        ? Icons.keyboard_arrow_up
                        : Icons.keyboard_arrow_down,
                    size: 48,
                    color: Colors.black,
                  ),
                ],
              ),
            ),
          ),

          if (_isExpanded)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 7),
              child: Column(
                children: _options.map((option) {
                  final bool isSelected =
                  _selectedValues.contains(option);

                  return GestureDetector(
                    onTap: () => _toggleOption(option),
                    child: Container(
                      height: 48,
                      decoration: BoxDecoration(
                        border: Border(
                          bottom: BorderSide(
                            color: const Color(0xFF777777),
                            width: option == _options.last ? 0 : 1,
                          ),
                        ),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              option,
                              style: TextStyle(
                                fontFamily: 'JosefinSlab',
                                fontSize: 31,
                                fontStyle: option == 'Main list' ||
                                    option == 'Potential list' ||
                                    option == 'Phantom list'
                                    ? FontStyle.italic
                                    : FontStyle.normal,
                                color: Colors.black,
                              ),
                            ),
                          ),
                          Container(
                            width: 28,
                            height: 28,
                            decoration: BoxDecoration(
                              border: Border.all(
                                color: Colors.black,
                                width: 2,
                              ),
                              color: const Color(0xFFD6D6D6),
                            ),
                            child: isSelected
                                ? const Icon(
                              Icons.check,
                              size: 24,
                              color: Colors.black,
                            )
                                : null,
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
        ],
      ),
    );
  }
}