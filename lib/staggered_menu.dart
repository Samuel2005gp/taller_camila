import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

// -------------------------------------------------------------
// WIDGET PRINCIPAL DEL PROYECTO
// -------------------------------------------------------------
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Staggered Animations Demo',
      debugShowCheckedModeBanner: false,
      home: const DemoMenu(), // pantalla con las 3 demos
    );
  }
}

// -------------------------------------------------------------
// MENÚ PRINCIPAL: muestra botones para ir a cada demostración
// -------------------------------------------------------------
class DemoMenu extends StatelessWidget {
  const DemoMenu({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Demostraciones de Staggered Animations"),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // BOTÓN PARA LA DEMO 1
          ListTile(
            title: const Text("1. Menú Staggered Básico"),
            trailing: const Icon(Icons.arrow_forward_ios),
            onTap: () {
              // Navega a la pantalla del menú animado
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const StaggeredMenuDemo()),
              );
            },
          ),
          const Divider(),

          // BOTÓN PARA LA DEMO 2
          ListTile(
            title: const Text("2. Lista de Tarjetas (Staggered List)"),
            trailing: const Icon(Icons.arrow_forward_ios),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const CardListStaggeredDemo()),
              );
            },
          ),
          const Divider(),

          // BOTÓN PARA LA DEMO 3
          ListTile(
            title: const Text("3. Botones entrando desde distintos lados"),
            trailing: const Icon(Icons.arrow_forward_ios),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const MultiDirectionDemo()),
              );
            },
          ),
        ],
      ),
    );
  }
}

// DEMO 1 — MENÚ CON APARICIÓN ESCALONADA (STAGGERED MENU)
class StaggeredMenuDemo extends StatefulWidget {
  const StaggeredMenuDemo({super.key});

  @override
  State<StaggeredMenuDemo> createState() => _StaggeredMenuDemoState();
}

class _StaggeredMenuDemoState extends State<StaggeredMenuDemo>
    with SingleTickerProviderStateMixin {
  late AnimationController controller;
  late List<Animation<double>> animations;

  @override
  void initState() {
    super.initState();

    // CONTROLADOR DE ANIMACIÓN (dura 1 segundo)
    controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
    );

    // --------------------------------------------------------------
    // CREAMOS UNA ANIMACIÓN PARA CADA ÍTEM DEL MENÚ
    // cada una inicia en un intervalo distinto
    // → esto produce el efecto staggered
    // --------------------------------------------------------------
    animations = List.generate(4, (index) {
      return CurvedAnimation(
        parent: controller,
        curve: Interval(
          index * 0.2, // ejemplo: 0.0, 0.2, 0.4, 0.6
          1.0,
          curve: Curves.easeOut,
        ),
      );
    });

    // iniciamos la animación
    controller.forward();
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  // --------------------------------------------------------------
  // UI DEL MENÚ STAGGERED
  // --------------------------------------------------------------
  @override
  Widget build(BuildContext context) {
    final menuItems = ["Inicio", "Perfil", "Configuración", "Cerrar sesión"];

    return Scaffold(
      appBar: AppBar(title: const Text("Menú Staggered")),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(menuItems.length, (index) {
            return FadeTransition(
              opacity: animations[index], // aparece con efecto fade

              child: SlideTransition(
                // se desliza desde abajo hacia su posición final
                position: Tween(
                  begin: const Offset(0, 0.5),
                  end: Offset.zero,
                ).animate(animations[index]),

                child: Container(
                  margin: const EdgeInsets.all(10),
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.blueAccent,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    menuItems[index],
                    style: const TextStyle(color: Colors.white, fontSize: 18),
                  ),
                ),
              ),
            );
          }),
        ),
      ),
    );
  }
}

// DEMO 2 — LISTA CON ENTRADA ESCALONADA (STAGGERED LIST)
class CardListStaggeredDemo extends StatefulWidget {
  const CardListStaggeredDemo({super.key});

  @override
  State<CardListStaggeredDemo> createState() => _CardListStaggeredDemoState();
}

class _CardListStaggeredDemoState extends State<CardListStaggeredDemo>
    with SingleTickerProviderStateMixin {
  late AnimationController controller;

  @override
  void initState() {
    super.initState();

    // Controlador de 2 segundos
    controller = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    );

    controller.forward(); // iniciar animación
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  // --------------------------------------------------------------
  // UI: LISTA CON TARJETAS QUE APARECEN UNA TRAS OTRA
  // --------------------------------------------------------------
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Staggered List")),
      body: ListView.builder(
        padding: const EdgeInsets.all(20),
        itemCount: 6, // cantidad de tarjetas
        itemBuilder: (context, index) {
          return AnimatedBuilder(
            animation: controller,
            builder: (_, child) {
              // cada tarjeta inicia un poco más tarde que la anterior
              double start = index * 0.15;

              // valor entre 0 y 1, controlado por el tiempo del controller
              double value = (controller.value - start).clamp(0.0, 1.0);

              return Opacity(
                opacity: value, // aparece poco a poco

                child: Transform.translate(
                  offset: Offset(0, 50 * (1 - value)), // sube mientras aparece
                  child: child,
                ),
              );
            },

            // TARJETA (UI)
            child: Container(
              margin: const EdgeInsets.only(bottom: 20),
              padding: const EdgeInsets.all(25),
              decoration: BoxDecoration(
                color: Colors.teal,
                borderRadius: BorderRadius.circular(15),
              ),
              child: Text(
                "Tarjeta ${index + 1}",
                style: const TextStyle(color: Colors.white, fontSize: 20),
              ),
            ),
          );
        },
      ),
    );
  }
}

////////////////////////////////////////////////////////////////////
// DEMO 3 — BOTONES DESDE DIFERENTES DIRECCIONES (MULTI DIRECTION)
////////////////////////////////////////////////////////////////////
class MultiDirectionDemo extends StatefulWidget {
  const MultiDirectionDemo({super.key});

  @override
  State<MultiDirectionDemo> createState() => _MultiDirectionDemoState();
}

class _MultiDirectionDemoState extends State<MultiDirectionDemo>
    with SingleTickerProviderStateMixin {
  late AnimationController controller;

  late Animation<Offset> leftToRight;
  late Animation<Offset> rightToLeft;
  late Animation<Offset> bottomToUp;

  @override
  void initState() {
    super.initState();

    // Controlador general
    controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    );

    // --------------------------------------------------------------
    // BOTÓN 1 → Entra de izquierda a derecha
    // aparece entre 0.0 y 0.5 del tiempo
    // --------------------------------------------------------------
    leftToRight = Tween(begin: const Offset(-1, 0), end: Offset.zero).animate(
      CurvedAnimation(parent: controller, curve: const Interval(0.0, 0.5)),
    );

    // --------------------------------------------------------------
    // BOTÓN 2 → Entra de derecha a izquierda
    // aparece entre 0.3 y 0.8 del tiempo
    // --------------------------------------------------------------
    rightToLeft = Tween(begin: const Offset(1, 0), end: Offset.zero).animate(
      CurvedAnimation(parent: controller, curve: const Interval(0.3, 0.8)),
    );

    // --------------------------------------------------------------
    // BOTÓN 3 → Entra desde abajo
    // aparece al final: entre 0.6 y 1.0
    // --------------------------------------------------------------
    bottomToUp = Tween(begin: const Offset(0, 1), end: Offset.zero).animate(
      CurvedAnimation(parent: controller, curve: const Interval(0.6, 1.0)),
    );

    controller.forward(); // inicia la animación
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  // --------------------------------------------------------------
  // UI DE LOS 3 BOTONES ANIMADOS
  // --------------------------------------------------------------
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Animaciones desde distintas direcciones")),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // BOTÓN 1 — IZQUIERDA → DERECHA
            SlideTransition(
              position: leftToRight,
              child: ElevatedButton(
                onPressed: () {},
                child: const Text("Izquierda → Derecha"),
              ),
            ),
            const SizedBox(height: 25),

            // BOTÓN 2 — DERECHA → IZQUIERDA
            SlideTransition(
              position: rightToLeft,
              child: ElevatedButton(
                onPressed: () {},
                child: const Text("Derecha → Izquierda"),
              ),
            ),
            const SizedBox(height: 25),

            // BOTÓN 3 — ABAJO → ARRIBA
            SlideTransition(
              position: bottomToUp,
              child: ElevatedButton(
                onPressed: () {},
                child: const Text("Abajo → Arriba"),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
