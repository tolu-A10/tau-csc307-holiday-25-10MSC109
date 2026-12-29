
class ConversionLogic {
  static double convertTemperature(
      double value,
      String from,
      String to,
      ) {
    double celsius;

    if (from == 'Celsius') {
      celsius = value;
    } else {
      celsius = (value - 32) * 5 / 9;
    }

    if (to == 'Celsius') {
      return celsius;
    }

    return (celsius * 9 / 5) + 32;
  }

  static double convertLength(
      double value,
      String from,
      String to,
      ) {
    double metres;

    switch (from) {
      case 'Metres':
        metres = value;
        break;
      case 'Centimetres':
        metres = value / 100;
        break;
      case 'Feet':
        metres = value * 0.3048;
        break;
      default:
        metres = value;
    }

    switch (to) {
      case 'Metres':
        return metres;
      case 'Centimetres':
        return metres * 100;
      case 'Feet':
        return metres / 0.3048;
      default:
        return metres;
    }
  }

  static double convertWeight(
      double value,
      String from,
      String to,
      ) {
    if (from == to) return value;

    if (from == 'Kilograms') {
      return value * 2.2046226218;
    }

    return value / 2.2046226218;
  }
}

