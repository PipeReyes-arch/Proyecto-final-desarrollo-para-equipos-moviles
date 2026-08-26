import 'package:flutter/material.dart';
import '../services/auth_service.dart';

/// AppBar reutilizable en todos los dashboards, con botón de cerrar
/// sesión ubicado en el menú superior (como pide el manual) y acciones
/// adicionales opcionales (por ejemplo, el ícono de notificaciones).
PreferredSizeWidget buildAppBarConLogout(
  BuildContext context,
  String titulo, {
  List<Widget> acciones = const [],
}) {
  return AppBar(
    title: Text(titulo),
    actions: [
      ...acciones,
      IconButton(
        icon: const Icon(Icons.logout),
        tooltip: 'Cerrar sesión',
        onPressed: () async {
          final confirmar = await showDialog<bool>(
            context: context,
            builder: (ctx) => AlertDialog(
              title: const Text('Cerrar sesión'),
              content: const Text('¿Seguro que querés salir?'),
              actions: [
                TextButton(
                    onPressed: () => Navigator.pop(ctx, false),
                    child: const Text('Cancelar')),
                FilledButton(
                    onPressed: () => Navigator.pop(ctx, true),
                    child: const Text('Salir')),
              ],
            ),
          );
          if (confirmar == true) {
            await AuthService().logout();
          }
        },
      ),
    ],
  );
}
