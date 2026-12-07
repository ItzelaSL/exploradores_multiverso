import 'package:exploradores_multiverso/core/models/auth_model.dart';
import 'package:exploradores_multiverso/core/models/hallazgo_model.dart';
import 'package:exploradores_multiverso/core/models/personaje_model.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class LocalDatabaseService {
  static Database? _db;


 Future<Database> get database async {
    if (_db != null && _db!.isOpen) return _db!;
    _db = await initDb();
    return _db!;
  }

  Future<Database> initDb() async {
    final databasesPath = await getDatabasesPath();
    final path = join(databasesPath, 'exploradores.db');

      final db = await openDatabase(
        path,
        version: 1,
        onConfigure: _onConfigure,
        onCreate: _onCreate,
        onUpgrade: _onUpgrade,
        singleInstance: true,
      );

      return db;

  }

   Future<void> _onConfigure(Database db) async {
    await db.execute('PRAGMA foreign_keys = ON');
  }

  Future<void> _onCreate(Database db, int version) async {

    await db.execute(''' 
      CREATE TABLE IF NOT EXISTS  TBL_USUARIOS (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        celular TEXT NOT NULL UNIQUE,
        fechaRegistro TEXT NOT NULL,
        Utilizado INTEGER NOT NULL
        )
    
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS  TBL_PERSONAJES (
        id INTEGER PRIMARY KEY,
        nombre TEXT,
        estado TEXT,
        especie TEXT,
        tipo TEXT,
        genero TEXT,
        origen TEXT,
        ubicacion TEXT,
        imagenURL TEXT,
        imagenLocal TEXT,
        totalEpisodios INTEGER,
        fechaActualizado TEXT
        )
       ''' );

        await db.execute(''' 
        CREATE TABLE IF NOT EXISTS  TBL_FAVORITOS (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          idUsuario INTEGER NOT NULL,
          idPersonaje INTEGER NOT NULL,
          fecha TEXT NOT NULL,
          UNIQUE(idUsuario, idPersonaje),
          FOREIGN KEY (idUsuario) REFERENCES TBL_USUARIOS(id) ON DELETE CASCADE,
          FOREIGN KEY (idPersonaje) REFERENCES TBL_PERSONAJES(id) ON DELETE CASCADE
        )
      ''');

      await db.execute(''' 
        CREATE TABLE IF NOT EXISTS  TBL_HALLAZGOS (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        idUsuario INTEGER NOT NULL,
        idPersonaje INTEGER NOT NULL,
        latitud REAL NOT NULL,
        longitud REAL NOT NULL,
        precision REAL,
        fotoRuta TEXT NOT NULL,
        origenFoto TEXT NOT NULL,
        fecha TEXT NOT NULL,
        nota TEXT,
        FOREIGN KEY (idUsuario) REFERENCES TBL_USUARIOS(id) ON DELETE CASCADE,
        FOREIGN KEY (idPersonaje) REFERENCES TBL_PERSONAJES(id) ON DELETE CASCADE
        )
        ''');

        await db.execute('CREATE INDEX IF NOT EXISTS idx_favoritos_usuario ON TBL_FAVORITOS(idUsuario)');
        await db.execute('CREATE INDEX IF NOT EXISTS idx_hallazgos_usuario ON TBL_HALLAZGOS(idUsuario)');


  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {}

  Future<Usuario?> obtenerUsuarioPorCelular(String celular) async {
    final db = await database;
    final result = await db.query(
      'TBL_USUARIOS',
      where: 'celular = ?',
      whereArgs: [celular],
      limit: 1,
    );

    if (result.isEmpty) return null;
    return Usuario.fromMap(result.first);
  }

  Future<int> insertarUsuario(Usuario usuario) async {
    final db = await database;
    return await db.insert('TBL_USUARIOS', usuario.toMap());
  }

 Future<void> guardarPersonaje(Personaje personaje) async {
    final db = await database;
    final datos = personaje.toMap();
    if (datos['imagenLocal'] == null) datos.remove('imagenLocal');
    final actualizados = await db.update(
      'TBL_PERSONAJES',
      datos,
      where: 'id = ?',
      whereArgs: [personaje.id],
    );
    if (actualizados == 0) {
      await db.insert('TBL_PERSONAJES', datos);
    }
  }

  Future<void> guardarPersonajes(List<Personaje> personajes) async {
    final db = await database;
    await db.transaction((txn) async {
      for (final personaje in personajes) {
        final datos = personaje.toMap()..remove('imagenLocal');
        final actualizados = await txn.update(
          'TBL_PERSONAJES',
          datos,
          where: 'id = ?',
          whereArgs: [personaje.id],
        );
        if (actualizados == 0) {
          await txn.insert('TBL_PERSONAJES', datos);
        }
      }
    });
  }

  Future<List<Personaje>> obtenerPersonajesGuardados(String nombre) async {
    final db = await database;
    final resultado = await db.query(
      'TBL_PERSONAJES',
      where: 'nombre LIKE ?',
      whereArgs: ['%$nombre%'],
      orderBy: 'id',
    );
    return resultado.map(Personaje.fromMap).toList();
  }

  Future<void> agregarFavorito(int idUsuario, Personaje personaje) async {
    final db = await database;
    await guardarPersonaje(personaje);
    await db.insert(
      'TBL_FAVORITOS',
      {
        'idUsuario': idUsuario,
        'idPersonaje': personaje.id,
        'fecha': DateTime.now().toIso8601String(),
      },
      conflictAlgorithm: ConflictAlgorithm.ignore,
    );
  }

  Future<void> eliminarFavorito(int idUsuario, int idPersonaje) async {
    final db = await database;
    await db.delete(
      'TBL_FAVORITOS',
      where: 'idUsuario = ? AND idPersonaje = ?',
      whereArgs: [idUsuario, idPersonaje],
    );
  }

  Future<List<Personaje>> obtenerFavoritos(int idUsuario) async {
    final db = await database;
    final resultado = await db.rawQuery('''
      SELECT p.*
      FROM TBL_FAVORITOS f
      INNER JOIN TBL_PERSONAJES p ON p.id = f.idPersonaje
      WHERE f.idUsuario = ?
      ORDER BY f.fecha DESC
    ''', [idUsuario]);
    return resultado.map(Personaje.fromMap).toList();
  }

  Future<int> insertarHallazgo(Hallazgo hallazgo, Personaje personaje) async {
    final db = await database;
    await guardarPersonaje(personaje);
    return db.insert('TBL_HALLAZGOS', hallazgo.toMap());
  }

  Future<List<Hallazgo>> obtenerHallazgos(int idUsuario) async {
    final db = await database;
    final resultado = await db.rawQuery('''
        SELECT h.*,
          p.nombre AS pNombre,
          p.estado AS pEstado,
          p.especie AS pEspecie,
          p.tipo AS pTipo,
          p.genero AS pGenero,
          p.origen AS pOrigen,
          p.ubicacion AS pUbicacion,
          p.imagenURL AS pImagenURL,
          p.imagenLocal AS pImagenLocal,
          p.totalEpisodios AS pTotalEpisodios
        FROM TBL_HALLAZGOS h
        INNER JOIN TBL_PERSONAJES p ON p.id = h.idPersonaje
        WHERE h.idUsuario = ?
        ORDER BY h.fecha DESC
      ''', [idUsuario]);

      return resultado.map((fila) {
        final personaje = Personaje.fromMap({
          'id': fila['idPersonaje'],
          'nombre': fila['pNombre'],
          'estado': fila['pEstado'],
          'especie': fila['pEspecie'],
          'tipo': fila['pTipo'],
          'genero': fila['pGenero'],
          'origen': fila['pOrigen'],
          'ubicacion': fila['pUbicacion'],
          'imagenURL': fila['pImagenURL'],
          'imagenLocal': fila['pImagenLocal'],
          'totalEpisodios': fila['pTotalEpisodios'],
        });
        return Hallazgo.fromMap(fila, personaje: personaje);
      }).toList();
    }


    Future<List<Usuario>> obtenerUsuarios() async {
    final db = await database;
    final resultado = await db.query('TBL_USUARIOS', orderBy: 'fechaRegistro DESC');
    return resultado.map(Usuario.fromMap).toList();
  }

  Future<void> actualizarSesion(int idUsuario, bool abierta) async {
    final db = await database;
    await db.update(
      'TBL_USUARIOS',
      {'Utilizado': abierta ? 1 : 0},
      where: 'id = ?',
      whereArgs: [idUsuario],
    );
  }







}