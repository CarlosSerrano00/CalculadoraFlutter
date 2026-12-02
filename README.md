# Calculadora científica

Aplicación Flutter con operaciones básicas, paréntesis, potencias, raíces,
logaritmos, porcentajes, constantes y funciones trigonométricas.
La interfaz combina bordes y sombras marcadas del neobrutalismo con una paleta
morada y roja y superficies redondeadas inspiradas en el claymorphism.

## Uso

- Ejecuta la aplicación con `flutter run`.
- Las funciones `sin`, `cos` y `tan` trabajan en **grados**. Al pulsarlas o
  pulsar `√`, escribe el argumento y cierra el paréntesis.
- `x²` eleva al cuadrado y `^` permite introducir cualquier exponente.
- `∛` calcula la raíz cúbica. Con `ⁿ√` introduce el índice, una coma y el
  número, y cierra el paréntesis: `root(4,16)` da 2. El índice debe ser un
  entero distinto de cero; para números negativos debe ser impar.
- `log` calcula el logaritmo en base 10 y `ln` el logaritmo natural. Ambos
  requieren un argumento positivo y un paréntesis de cierre.
- `%` divide el valor anterior entre 100: `200×10%` da 20 y `200+10%` da 200.1.
- `Ans` utiliza el último resultado calculado; `C` limpia la expresión sin
  borrar ese resultado. `⌫` borra la última entrada.
- El botón de historial muestra y permite borrar los cálculos correctos de la
  sesión. El historial no se conserva al cerrar la aplicación.
- El botón del sol o la luna cambia entre modo oscuro y claro durante la sesión;
  la aplicación inicia en modo oscuro.
- Se muestran hasta 12 cifras significativas. El cálculo usa números de punto
  flotante, por lo que puede haber pequeñas aproximaciones.

## Organización

- `lib/main.dart`: interfaz, botones y estado de la calculadora.
- `lib/calculator_engine.dart`: interpretación y cálculo de expresiones.
- `test/`: pruebas del motor y de la interfaz. Ejecútalas con `flutter test`.
