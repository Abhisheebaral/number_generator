import 'package:material_ui/material_ui.dart';

class NumberGeneratorPage extends StatefulWidget {
  const NumberGeneratorPage({super.key});

  @override
  State<NumberGeneratorPage> createState() => _NumberGeneratorPageState();
}

class _NumberGeneratorPageState extends State<NumberGeneratorPage> {
  //Variable declare
  static const int totalRounds = 10;

  // All numbers from 1 to 100
  final List<int> numbers = List.generate(100, (index) => index + 1);

  int leftNumber = 0;
  int rightNumber = 0;
  int correct = 0;
  int incorrect = 0;
  int? tappedNumber; // the box that was just clicked

  bool get gameOver => correct + incorrect == totalRounds;

  final _gap = const SizedBox(height: 10);

  @override
  void initState() {
    super.initState();
    generateNumbers();
  }

  // Mix the list every round and take the first two numbers.
  // If both numbers are equal, pick again until they are different.
  // The same number can come again in a later round, but the two
  // boxes are never equal.
  void generateNumbers() {
    do {
      numbers.shuffle();
      leftNumber = numbers[0];
      rightNumber = numbers[1];
    } while (leftNumber == rightNumber);
  }

  // Check whether the tapped number is the bigger one
  Future<void> checkAnswer(int selected, int other) async {
    if (tappedNumber != null) return; // ignore a second click

    // Make the clicked box darker
    setState(() {
      tappedNumber = selected;
    });

    // Wait a little so the colour can be seen
    await Future.delayed(const Duration(milliseconds: 400));
    if (!mounted) return;

    setState(() {
      tappedNumber = null;
      if (selected > other) {
        correct++;
      } else {
        incorrect++;
      }
      if (!gameOver) generateNumbers();
    });
  }

  void restart() {
    setState(() {
      correct = 0;
      incorrect = 0;
      generateNumbers();
    });
  }

  Widget numberBox(int number, int other) {
    return ElevatedButton(
      onPressed: gameOver ? null : () => checkAnswer(number, other),
      style: ElevatedButton.styleFrom(
        // light pink normally, darker pink when clicked
        backgroundColor: tappedNumber == number
            ? Colors.pink[300]
            : Colors.pink[100],
        foregroundColor: Colors.black,
        // colour after 10 rounds, when the box is disabled
        disabledBackgroundColor: Colors.grey[300],
        disabledForegroundColor: Colors.black54,
        fixedSize: const Size(130, 170),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      child: Text(
        "$number",
        style: const TextStyle(fontSize: 44, fontWeight: FontWeight.bold),
      ),
    );
  }

  //Ui
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.pink[50],
      appBar: AppBar(
        title: const Text("Number Generator"),
        centerTitle: true,
      ),
      body: Padding(

  padding: const EdgeInsets.only(left: 10, right: 10, top: 10, bottom: 150),
        // Center puts the game in the middle of the screen
        child: Center(
          child: SingleChildScrollView(
            // Container holds the whole game
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 8),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
              ),
              // Column places items from top to bottom
              child: Column(
                children: [
                  Text(
                    "Round ${gameOver ? totalRounds : correct + incorrect + 1} of $totalRounds",
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  _gap,
                  _gap,
                  // Row places the two number boxes side by side
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      numberBox(leftNumber, rightNumber),
                      numberBox(rightNumber, leftNumber),
                    ],
                  ),
                  _gap,
                  _gap,
                  // Result appears only after 10 rounds
                  if (gameOver) ...[
                    const Text(
                      "Result",
                      style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                    ),
                    Text("Correct: $correct", style: const TextStyle(fontSize: 20)),
                    Text(
                      "Incorrect: $incorrect",
                      style: const TextStyle(fontSize: 20),
                    ),
                    _gap,
                    Text(
                      correct > incorrect ? "You Won!" : "You Lose!",
                      style: const TextStyle(
                        fontSize: 30,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    _gap,
                  ],
                  ElevatedButton(
                    onPressed: tappedNumber == null ? restart : null,
                    child: const Text("Reset Again"),
                  ),
                ],
              ),
            ),

          ),
        ),
      ),
    );
  }
}