import admin from 'firebase-admin';

const hrUsers = [
  { nombre: 'Felipe Reyes', usuario: 'felipe.reyes' },
  { nombre: 'Nicolas Garcia', usuario: 'nicolas.garcia' },
  { nombre: 'Catalina Amaya', usuario: 'catalina.amaya' },
];
const password = '12345678';

admin.initializeApp();
const auth = admin.auth();
const db = admin.firestore();

const emailTecnico = (usuario) => `${usuario}@cuentas.rrhh.invalid`;

for (const datos of hrUsers) {
  const email = emailTecnico(datos.usuario);
  let user;
  try {
    user = await auth.getUserByEmail(email);
    user = await auth.updateUser(user.uid, { password, displayName: datos.nombre, disabled: false });
    console.log(`Actualizado: ${datos.usuario}`);
  } catch (error) {
    if (error.code !== 'auth/user-not-found') throw error;
    user = await auth.createUser({ email, password, displayName: datos.nombre });
    console.log(`Creado: ${datos.usuario}`);
  }

  await db.collection('users').doc(user.uid).set({
    id_usuario: user.uid,
    uid: user.uid,
    nombre: datos.nombre,
    usuario: datos.usuario,
    rol: 'rrhh',
    estado: 'activo',
    fechaCreacion: admin.firestore.FieldValue.serverTimestamp(),
  }, { merge: true });
}

console.log('Aprovisionamiento de RRHH finalizado.');
