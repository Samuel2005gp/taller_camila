import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Staggered Animations Demo',
      debugShowCheckedModeBanner: false,
      home: const DemoMenu(),
    );
  }
}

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
          // OPCIÓN 1
          ListTile(
            title: const Text("1. Menú Staggered Básico"),
            trailing: const Icon(Icons.arrow_forward_ios),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const StaggeredMenuDemo()),
              );
            },
          ),
          const Divider(),

          // OPCIÓN 2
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

          // OPCIÓN 3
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

////////////////////////////////////////////////////////////////////
// DEMO 1 — MENÚ QUE APARECE EN CASCADA (STAGGERED MENU)
////////////////////////////////////////////////////////////////////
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

    // CONTROLADOR DE 1 SEGUNDO
    controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
    );

    // Se crean animaciones escalonadas (cada una inicia más tarde)
    animations = List.generate(4, (index) {
      return CurvedAnimation(
        parent: controller,
        curve: Interval(
          index * 0.2, // inicios: 0.0, 0.2, 0.4, 0.6
          1.0,
          curve: Curves.easeOut,
        ),
      );
    });

    controller.forward(); // inicia la animación
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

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
              opacity: animations[index], // aparece con fade
              child: SlideTransition(
                // se mueve desde abajo hacia su posición final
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

////////////////////////////////////////////////////////////////////
// DEMO 2 — LISTA CON ENTRADA ESCALONADA (STAGGERED LIST)
////////////////////////////////////////////////////////////////////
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

    controller = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    );

    controller.forward(); // iniciar animación
  }

  @override
  void dispose() => controller.dispose();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Staggered List")),
      body: ListView.builder(
        padding: const EdgeInsets.all(20),
        itemCount: 6,
        itemBuilder: (context, index) {
          return AnimatedBuilder(
            animation: controller,
            builder: (_, child) {
              double start = index * 0.15; // retraso por tarjeta
              double value = (controller.value - start).clamp(0.0, 1.0);

              return Opacity(
                opacity: value, // aparece gradualmente
                child: Transform.translate(
                  offset: Offset(0, 50 * (1 - value)), // se desplaza hacia arriba
                  child: child,
                ),
              );
            },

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
// DEMO 3 — BOTONES DESDE DISTINTAS DIRECCIONES (MULTI DIRECTION)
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

    controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    );

    // Animación 1: izquierda → derecha
    leftToRight = Tween(begin: const Offset(-1, 0), end: Offset.zero).animate(
      CurvedAnimation(parent: controller, curve: const Interval(0.0, 0.5)),
    );

    // Animación 2: derecha → izquierda
    rightToLeft = Tween(begin: const Offset(1, 0), end: Offset.zero).animate(
      CurvedAnimation(parent: controller, curve: const Interval(0.3, 0.8)),
    );

    // Animación 3: abajo → arriba
    bottomToUp = Tween(begin: const Offset(0, 1), end: Offset.zero).animate(
      CurvedAnimation(parent: controller, curve: const Interval(0.6, 1.0)),
    );

    controller.forward();
  }

  @override
  void dispose() => controller.dispose();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Animaciones desde distintas direcciones")),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SlideTransition(
              position: leftToRight,
              child: ElevatedButton(
                onPressed: () {},
                child: const Text("Izquierda → Derecha"),
              ),
            ),
            const SizedBox(height: 25),

            SlideTransition(
              position: rightToLeft,
              child: ElevatedButton(
                onPressed: () {},
                child: const Text("Derecha → Izquierda"),
              ),
            ),
            const SizedBox(height: 25),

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
