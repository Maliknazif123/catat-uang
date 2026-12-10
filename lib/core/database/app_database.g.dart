// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $KategoriTable extends Kategori
    with TableInfo<$KategoriTable, KategoriData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $KategoriTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _namaMeta = const VerificationMeta('nama');
  @override
  late final GeneratedColumn<String> nama = GeneratedColumn<String>(
    'nama',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 40,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ikonMeta = const VerificationMeta('ikon');
  @override
  late final GeneratedColumn<String> ikon = GeneratedColumn<String>(
    'ikon',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('lainnya'),
  );
  static const VerificationMeta _warnaMeta = const VerificationMeta('warna');
  @override
  late final GeneratedColumn<int> warna = GeneratedColumn<int>(
    'warna',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<JenisTransaksi, int> jenis =
      GeneratedColumn<int>(
        'jenis',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<JenisTransaksi>($KategoriTable.$converterjenis);
  static const VerificationMeta _bawaanMeta = const VerificationMeta('bawaan');
  @override
  late final GeneratedColumn<bool> bawaan = GeneratedColumn<bool>(
    'bawaan',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("bawaan" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _urutanMeta = const VerificationMeta('urutan');
  @override
  late final GeneratedColumn<int> urutan = GeneratedColumn<int>(
    'urutan',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    nama,
    ikon,
    warna,
    jenis,
    bawaan,
    urutan,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'kategori';
  @override
  VerificationContext validateIntegrity(
    Insertable<KategoriData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('nama')) {
      context.handle(
        _namaMeta,
        nama.isAcceptableOrUnknown(data['nama']!, _namaMeta),
      );
    } else if (isInserting) {
      context.missing(_namaMeta);
    }
    if (data.containsKey('ikon')) {
      context.handle(
        _ikonMeta,
        ikon.isAcceptableOrUnknown(data['ikon']!, _ikonMeta),
      );
    }
    if (data.containsKey('warna')) {
      context.handle(
        _warnaMeta,
        warna.isAcceptableOrUnknown(data['warna']!, _warnaMeta),
      );
    } else if (isInserting) {
      context.missing(_warnaMeta);
    }
    if (data.containsKey('bawaan')) {
      context.handle(
        _bawaanMeta,
        bawaan.isAcceptableOrUnknown(data['bawaan']!, _bawaanMeta),
      );
    }
    if (data.containsKey('urutan')) {
      context.handle(
        _urutanMeta,
        urutan.isAcceptableOrUnknown(data['urutan']!, _urutanMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  KategoriData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return KategoriData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      nama: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nama'],
      )!,
      ikon: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ikon'],
      )!,
      warna: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}warna'],
      )!,
      jenis: $KategoriTable.$converterjenis.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}jenis'],
        )!,
      ),
      bawaan: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}bawaan'],
      )!,
      urutan: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}urutan'],
      )!,
    );
  }

  @override
  $KategoriTable createAlias(String alias) {
    return $KategoriTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<JenisTransaksi, int, int> $converterjenis =
      const EnumIndexConverter<JenisTransaksi>(JenisTransaksi.values);
}

class KategoriData extends DataClass implements Insertable<KategoriData> {
  final int id;
  final String nama;

  /// Kunci ikon (lihat core/widgets/ikon_kategori.dart).
  final String ikon;

  /// Warna dalam format angka ARGB, misalnya 0xFF4CAF50.
  final int warna;

  /// Kategori untuk pengeluaran atau pemasukan.
  final JenisTransaksi jenis;

  /// true untuk kategori bawaan aplikasi (tidak bisa dihapus).
  final bool bawaan;
  final int urutan;
  const KategoriData({
    required this.id,
    required this.nama,
    required this.ikon,
    required this.warna,
    required this.jenis,
    required this.bawaan,
    required this.urutan,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['nama'] = Variable<String>(nama);
    map['ikon'] = Variable<String>(ikon);
    map['warna'] = Variable<int>(warna);
    {
      map['jenis'] = Variable<int>($KategoriTable.$converterjenis.toSql(jenis));
    }
    map['bawaan'] = Variable<bool>(bawaan);
    map['urutan'] = Variable<int>(urutan);
    return map;
  }

  KategoriCompanion toCompanion(bool nullToAbsent) {
    return KategoriCompanion(
      id: Value(id),
      nama: Value(nama),
      ikon: Value(ikon),
      warna: Value(warna),
      jenis: Value(jenis),
      bawaan: Value(bawaan),
      urutan: Value(urutan),
    );
  }

  factory KategoriData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return KategoriData(
      id: serializer.fromJson<int>(json['id']),
      nama: serializer.fromJson<String>(json['nama']),
      ikon: serializer.fromJson<String>(json['ikon']),
      warna: serializer.fromJson<int>(json['warna']),
      jenis: $KategoriTable.$converterjenis.fromJson(
        serializer.fromJson<int>(json['jenis']),
      ),
      bawaan: serializer.fromJson<bool>(json['bawaan']),
      urutan: serializer.fromJson<int>(json['urutan']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'nama': serializer.toJson<String>(nama),
      'ikon': serializer.toJson<String>(ikon),
      'warna': serializer.toJson<int>(warna),
      'jenis': serializer.toJson<int>(
        $KategoriTable.$converterjenis.toJson(jenis),
      ),
      'bawaan': serializer.toJson<bool>(bawaan),
      'urutan': serializer.toJson<int>(urutan),
    };
  }

  KategoriData copyWith({
    int? id,
    String? nama,
    String? ikon,
    int? warna,
    JenisTransaksi? jenis,
    bool? bawaan,
    int? urutan,
  }) => KategoriData(
    id: id ?? this.id,
    nama: nama ?? this.nama,
    ikon: ikon ?? this.ikon,
    warna: warna ?? this.warna,
    jenis: jenis ?? this.jenis,
    bawaan: bawaan ?? this.bawaan,
    urutan: urutan ?? this.urutan,
  );
  KategoriData copyWithCompanion(KategoriCompanion data) {
    return KategoriData(
      id: data.id.present ? data.id.value : this.id,
      nama: data.nama.present ? data.nama.value : this.nama,
      ikon: data.ikon.present ? data.ikon.value : this.ikon,
      warna: data.warna.present ? data.warna.value : this.warna,
      jenis: data.jenis.present ? data.jenis.value : this.jenis,
      bawaan: data.bawaan.present ? data.bawaan.value : this.bawaan,
      urutan: data.urutan.present ? data.urutan.value : this.urutan,
    );
  }

  @override
  String toString() {
    return (StringBuffer('KategoriData(')
          ..write('id: $id, ')
          ..write('nama: $nama, ')
          ..write('ikon: $ikon, ')
          ..write('warna: $warna, ')
          ..write('jenis: $jenis, ')
          ..write('bawaan: $bawaan, ')
          ..write('urutan: $urutan')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, nama, ikon, warna, jenis, bawaan, urutan);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is KategoriData &&
          other.id == this.id &&
          other.nama == this.nama &&
          other.ikon == this.ikon &&
          other.warna == this.warna &&
          other.jenis == this.jenis &&
          other.bawaan == this.bawaan &&
          other.urutan == this.urutan);
}

class KategoriCompanion extends UpdateCompanion<KategoriData> {
  final Value<int> id;
  final Value<String> nama;
  final Value<String> ikon;
  final Value<int> warna;
  final Value<JenisTransaksi> jenis;
  final Value<bool> bawaan;
  final Value<int> urutan;
  const KategoriCompanion({
    this.id = const Value.absent(),
    this.nama = const Value.absent(),
    this.ikon = const Value.absent(),
    this.warna = const Value.absent(),
    this.jenis = const Value.absent(),
    this.bawaan = const Value.absent(),
    this.urutan = const Value.absent(),
  });
  KategoriCompanion.insert({
    this.id = const Value.absent(),
    required String nama,
    this.ikon = const Value.absent(),
    required int warna,
    required JenisTransaksi jenis,
    this.bawaan = const Value.absent(),
    this.urutan = const Value.absent(),
  }) : nama = Value(nama),
       warna = Value(warna),
       jenis = Value(jenis);
  static Insertable<KategoriData> custom({
    Expression<int>? id,
    Expression<String>? nama,
    Expression<String>? ikon,
    Expression<int>? warna,
    Expression<int>? jenis,
    Expression<bool>? bawaan,
    Expression<int>? urutan,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (nama != null) 'nama': nama,
      if (ikon != null) 'ikon': ikon,
      if (warna != null) 'warna': warna,
      if (jenis != null) 'jenis': jenis,
      if (bawaan != null) 'bawaan': bawaan,
      if (urutan != null) 'urutan': urutan,
    });
  }

  KategoriCompanion copyWith({
    Value<int>? id,
    Value<String>? nama,
    Value<String>? ikon,
    Value<int>? warna,
    Value<JenisTransaksi>? jenis,
    Value<bool>? bawaan,
    Value<int>? urutan,
  }) {
    return KategoriCompanion(
      id: id ?? this.id,
      nama: nama ?? this.nama,
      ikon: ikon ?? this.ikon,
      warna: warna ?? this.warna,
      jenis: jenis ?? this.jenis,
      bawaan: bawaan ?? this.bawaan,
      urutan: urutan ?? this.urutan,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (nama.present) {
      map['nama'] = Variable<String>(nama.value);
    }
    if (ikon.present) {
      map['ikon'] = Variable<String>(ikon.value);
    }
    if (warna.present) {
      map['warna'] = Variable<int>(warna.value);
    }
    if (jenis.present) {
      map['jenis'] = Variable<int>(
        $KategoriTable.$converterjenis.toSql(jenis.value),
      );
    }
    if (bawaan.present) {
      map['bawaan'] = Variable<bool>(bawaan.value);
    }
    if (urutan.present) {
      map['urutan'] = Variable<int>(urutan.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('KategoriCompanion(')
          ..write('id: $id, ')
          ..write('nama: $nama, ')
          ..write('ikon: $ikon, ')
          ..write('warna: $warna, ')
          ..write('jenis: $jenis, ')
          ..write('bawaan: $bawaan, ')
          ..write('urutan: $urutan')
          ..write(')'))
        .toString();
  }
}

class $TransaksiTable extends Transaksi
    with TableInfo<$TransaksiTable, TransaksiData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TransaksiTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<JenisTransaksi, int> jenis =
      GeneratedColumn<int>(
        'jenis',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<JenisTransaksi>($TransaksiTable.$converterjenis);
  static const VerificationMeta _nominalMeta = const VerificationMeta(
    'nominal',
  );
  @override
  late final GeneratedColumn<int> nominal = GeneratedColumn<int>(
    'nominal',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _kategoriIdMeta = const VerificationMeta(
    'kategoriId',
  );
  @override
  late final GeneratedColumn<int> kategoriId = GeneratedColumn<int>(
    'kategori_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES kategori (id)',
    ),
  );
  static const VerificationMeta _catatanMeta = const VerificationMeta(
    'catatan',
  );
  @override
  late final GeneratedColumn<String> catatan = GeneratedColumn<String>(
    'catatan',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _tanggalMeta = const VerificationMeta(
    'tanggal',
  );
  @override
  late final GeneratedColumn<DateTime> tanggal = GeneratedColumn<DateTime>(
    'tanggal',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _tagihanIdMeta = const VerificationMeta(
    'tagihanId',
  );
  @override
  late final GeneratedColumn<int> tagihanId = GeneratedColumn<int>(
    'tagihan_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dibuatPadaMeta = const VerificationMeta(
    'dibuatPada',
  );
  @override
  late final GeneratedColumn<DateTime> dibuatPada = GeneratedColumn<DateTime>(
    'dibuat_pada',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    jenis,
    nominal,
    kategoriId,
    catatan,
    tanggal,
    tagihanId,
    dibuatPada,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'transaksi';
  @override
  VerificationContext validateIntegrity(
    Insertable<TransaksiData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('nominal')) {
      context.handle(
        _nominalMeta,
        nominal.isAcceptableOrUnknown(data['nominal']!, _nominalMeta),
      );
    } else if (isInserting) {
      context.missing(_nominalMeta);
    }
    if (data.containsKey('kategori_id')) {
      context.handle(
        _kategoriIdMeta,
        kategoriId.isAcceptableOrUnknown(data['kategori_id']!, _kategoriIdMeta),
      );
    } else if (isInserting) {
      context.missing(_kategoriIdMeta);
    }
    if (data.containsKey('catatan')) {
      context.handle(
        _catatanMeta,
        catatan.isAcceptableOrUnknown(data['catatan']!, _catatanMeta),
      );
    }
    if (data.containsKey('tanggal')) {
      context.handle(
        _tanggalMeta,
        tanggal.isAcceptableOrUnknown(data['tanggal']!, _tanggalMeta),
      );
    } else if (isInserting) {
      context.missing(_tanggalMeta);
    }
    if (data.containsKey('tagihan_id')) {
      context.handle(
        _tagihanIdMeta,
        tagihanId.isAcceptableOrUnknown(data['tagihan_id']!, _tagihanIdMeta),
      );
    }
    if (data.containsKey('dibuat_pada')) {
      context.handle(
        _dibuatPadaMeta,
        dibuatPada.isAcceptableOrUnknown(data['dibuat_pada']!, _dibuatPadaMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  TransaksiData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TransaksiData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      jenis: $TransaksiTable.$converterjenis.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}jenis'],
        )!,
      ),
      nominal: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}nominal'],
      )!,
      kategoriId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}kategori_id'],
      )!,
      catatan: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}catatan'],
      )!,
      tanggal: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}tanggal'],
      )!,
      tagihanId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}tagihan_id'],
      ),
      dibuatPada: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}dibuat_pada'],
      )!,
    );
  }

  @override
  $TransaksiTable createAlias(String alias) {
    return $TransaksiTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<JenisTransaksi, int, int> $converterjenis =
      const EnumIndexConverter<JenisTransaksi>(JenisTransaksi.values);
}

class TransaksiData extends DataClass implements Insertable<TransaksiData> {
  final int id;
  final JenisTransaksi jenis;

  /// Nominal dalam Rupiah (bilangan bulat, tanpa sen).
  final int nominal;
  final int kategoriId;
  final String catatan;
  final DateTime tanggal;

  /// Diisi kalau transaksi ini dibuat dari tombol "Sudah bayar".
  final int? tagihanId;
  final DateTime dibuatPada;
  const TransaksiData({
    required this.id,
    required this.jenis,
    required this.nominal,
    required this.kategoriId,
    required this.catatan,
    required this.tanggal,
    this.tagihanId,
    required this.dibuatPada,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    {
      map['jenis'] = Variable<int>(
        $TransaksiTable.$converterjenis.toSql(jenis),
      );
    }
    map['nominal'] = Variable<int>(nominal);
    map['kategori_id'] = Variable<int>(kategoriId);
    map['catatan'] = Variable<String>(catatan);
    map['tanggal'] = Variable<DateTime>(tanggal);
    if (!nullToAbsent || tagihanId != null) {
      map['tagihan_id'] = Variable<int>(tagihanId);
    }
    map['dibuat_pada'] = Variable<DateTime>(dibuatPada);
    return map;
  }

  TransaksiCompanion toCompanion(bool nullToAbsent) {
    return TransaksiCompanion(
      id: Value(id),
      jenis: Value(jenis),
      nominal: Value(nominal),
      kategoriId: Value(kategoriId),
      catatan: Value(catatan),
      tanggal: Value(tanggal),
      tagihanId: tagihanId == null && nullToAbsent
          ? const Value.absent()
          : Value(tagihanId),
      dibuatPada: Value(dibuatPada),
    );
  }

  factory TransaksiData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TransaksiData(
      id: serializer.fromJson<int>(json['id']),
      jenis: $TransaksiTable.$converterjenis.fromJson(
        serializer.fromJson<int>(json['jenis']),
      ),
      nominal: serializer.fromJson<int>(json['nominal']),
      kategoriId: serializer.fromJson<int>(json['kategoriId']),
      catatan: serializer.fromJson<String>(json['catatan']),
      tanggal: serializer.fromJson<DateTime>(json['tanggal']),
      tagihanId: serializer.fromJson<int?>(json['tagihanId']),
      dibuatPada: serializer.fromJson<DateTime>(json['dibuatPada']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'jenis': serializer.toJson<int>(
        $TransaksiTable.$converterjenis.toJson(jenis),
      ),
      'nominal': serializer.toJson<int>(nominal),
      'kategoriId': serializer.toJson<int>(kategoriId),
      'catatan': serializer.toJson<String>(catatan),
      'tanggal': serializer.toJson<DateTime>(tanggal),
      'tagihanId': serializer.toJson<int?>(tagihanId),
      'dibuatPada': serializer.toJson<DateTime>(dibuatPada),
    };
  }

  TransaksiData copyWith({
    int? id,
    JenisTransaksi? jenis,
    int? nominal,
    int? kategoriId,
    String? catatan,
    DateTime? tanggal,
    Value<int?> tagihanId = const Value.absent(),
    DateTime? dibuatPada,
  }) => TransaksiData(
    id: id ?? this.id,
    jenis: jenis ?? this.jenis,
    nominal: nominal ?? this.nominal,
    kategoriId: kategoriId ?? this.kategoriId,
    catatan: catatan ?? this.catatan,
    tanggal: tanggal ?? this.tanggal,
    tagihanId: tagihanId.present ? tagihanId.value : this.tagihanId,
    dibuatPada: dibuatPada ?? this.dibuatPada,
  );
  TransaksiData copyWithCompanion(TransaksiCompanion data) {
    return TransaksiData(
      id: data.id.present ? data.id.value : this.id,
      jenis: data.jenis.present ? data.jenis.value : this.jenis,
      nominal: data.nominal.present ? data.nominal.value : this.nominal,
      kategoriId: data.kategoriId.present
          ? data.kategoriId.value
          : this.kategoriId,
      catatan: data.catatan.present ? data.catatan.value : this.catatan,
      tanggal: data.tanggal.present ? data.tanggal.value : this.tanggal,
      tagihanId: data.tagihanId.present ? data.tagihanId.value : this.tagihanId,
      dibuatPada: data.dibuatPada.present
          ? data.dibuatPada.value
          : this.dibuatPada,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TransaksiData(')
          ..write('id: $id, ')
          ..write('jenis: $jenis, ')
          ..write('nominal: $nominal, ')
          ..write('kategoriId: $kategoriId, ')
          ..write('catatan: $catatan, ')
          ..write('tanggal: $tanggal, ')
          ..write('tagihanId: $tagihanId, ')
          ..write('dibuatPada: $dibuatPada')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    jenis,
    nominal,
    kategoriId,
    catatan,
    tanggal,
    tagihanId,
    dibuatPada,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TransaksiData &&
          other.id == this.id &&
          other.jenis == this.jenis &&
          other.nominal == this.nominal &&
          other.kategoriId == this.kategoriId &&
          other.catatan == this.catatan &&
          other.tanggal == this.tanggal &&
          other.tagihanId == this.tagihanId &&
          other.dibuatPada == this.dibuatPada);
}

class TransaksiCompanion extends UpdateCompanion<TransaksiData> {
  final Value<int> id;
  final Value<JenisTransaksi> jenis;
  final Value<int> nominal;
  final Value<int> kategoriId;
  final Value<String> catatan;
  final Value<DateTime> tanggal;
  final Value<int?> tagihanId;
  final Value<DateTime> dibuatPada;
  const TransaksiCompanion({
    this.id = const Value.absent(),
    this.jenis = const Value.absent(),
    this.nominal = const Value.absent(),
    this.kategoriId = const Value.absent(),
    this.catatan = const Value.absent(),
    this.tanggal = const Value.absent(),
    this.tagihanId = const Value.absent(),
    this.dibuatPada = const Value.absent(),
  });
  TransaksiCompanion.insert({
    this.id = const Value.absent(),
    required JenisTransaksi jenis,
    required int nominal,
    required int kategoriId,
    this.catatan = const Value.absent(),
    required DateTime tanggal,
    this.tagihanId = const Value.absent(),
    this.dibuatPada = const Value.absent(),
  }) : jenis = Value(jenis),
       nominal = Value(nominal),
       kategoriId = Value(kategoriId),
       tanggal = Value(tanggal);
  static Insertable<TransaksiData> custom({
    Expression<int>? id,
    Expression<int>? jenis,
    Expression<int>? nominal,
    Expression<int>? kategoriId,
    Expression<String>? catatan,
    Expression<DateTime>? tanggal,
    Expression<int>? tagihanId,
    Expression<DateTime>? dibuatPada,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (jenis != null) 'jenis': jenis,
      if (nominal != null) 'nominal': nominal,
      if (kategoriId != null) 'kategori_id': kategoriId,
      if (catatan != null) 'catatan': catatan,
      if (tanggal != null) 'tanggal': tanggal,
      if (tagihanId != null) 'tagihan_id': tagihanId,
      if (dibuatPada != null) 'dibuat_pada': dibuatPada,
    });
  }

  TransaksiCompanion copyWith({
    Value<int>? id,
    Value<JenisTransaksi>? jenis,
    Value<int>? nominal,
    Value<int>? kategoriId,
    Value<String>? catatan,
    Value<DateTime>? tanggal,
    Value<int?>? tagihanId,
    Value<DateTime>? dibuatPada,
  }) {
    return TransaksiCompanion(
      id: id ?? this.id,
      jenis: jenis ?? this.jenis,
      nominal: nominal ?? this.nominal,
      kategoriId: kategoriId ?? this.kategoriId,
      catatan: catatan ?? this.catatan,
      tanggal: tanggal ?? this.tanggal,
      tagihanId: tagihanId ?? this.tagihanId,
      dibuatPada: dibuatPada ?? this.dibuatPada,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (jenis.present) {
      map['jenis'] = Variable<int>(
        $TransaksiTable.$converterjenis.toSql(jenis.value),
      );
    }
    if (nominal.present) {
      map['nominal'] = Variable<int>(nominal.value);
    }
    if (kategoriId.present) {
      map['kategori_id'] = Variable<int>(kategoriId.value);
    }
    if (catatan.present) {
      map['catatan'] = Variable<String>(catatan.value);
    }
    if (tanggal.present) {
      map['tanggal'] = Variable<DateTime>(tanggal.value);
    }
    if (tagihanId.present) {
      map['tagihan_id'] = Variable<int>(tagihanId.value);
    }
    if (dibuatPada.present) {
      map['dibuat_pada'] = Variable<DateTime>(dibuatPada.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TransaksiCompanion(')
          ..write('id: $id, ')
          ..write('jenis: $jenis, ')
          ..write('nominal: $nominal, ')
          ..write('kategoriId: $kategoriId, ')
          ..write('catatan: $catatan, ')
          ..write('tanggal: $tanggal, ')
          ..write('tagihanId: $tagihanId, ')
          ..write('dibuatPada: $dibuatPada')
          ..write(')'))
        .toString();
  }
}

class $TagihanTable extends Tagihan with TableInfo<$TagihanTable, TagihanData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TagihanTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _namaMeta = const VerificationMeta('nama');
  @override
  late final GeneratedColumn<String> nama = GeneratedColumn<String>(
    'nama',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 60,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nominalMeta = const VerificationMeta(
    'nominal',
  );
  @override
  late final GeneratedColumn<int> nominal = GeneratedColumn<int>(
    'nominal',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _kategoriIdMeta = const VerificationMeta(
    'kategoriId',
  );
  @override
  late final GeneratedColumn<int> kategoriId = GeneratedColumn<int>(
    'kategori_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES kategori (id)',
    ),
  );
  static const VerificationMeta _jatuhTempoMeta = const VerificationMeta(
    'jatuhTempo',
  );
  @override
  late final GeneratedColumn<DateTime> jatuhTempo = GeneratedColumn<DateTime>(
    'jatuh_tempo',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _hariAcuanMeta = const VerificationMeta(
    'hariAcuan',
  );
  @override
  late final GeneratedColumn<int> hariAcuan = GeneratedColumn<int>(
    'hari_acuan',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<Perulangan, int> perulangan =
      GeneratedColumn<int>(
        'perulangan',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<Perulangan>($TagihanTable.$converterperulangan);
  static const VerificationMeta _tenorTotalMeta = const VerificationMeta(
    'tenorTotal',
  );
  @override
  late final GeneratedColumn<int> tenorTotal = GeneratedColumn<int>(
    'tenor_total',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _tenorDibayarMeta = const VerificationMeta(
    'tenorDibayar',
  );
  @override
  late final GeneratedColumn<int> tenorDibayar = GeneratedColumn<int>(
    'tenor_dibayar',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _aktifMeta = const VerificationMeta('aktif');
  @override
  late final GeneratedColumn<bool> aktif = GeneratedColumn<bool>(
    'aktif',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("aktif" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _catatanMeta = const VerificationMeta(
    'catatan',
  );
  @override
  late final GeneratedColumn<String> catatan = GeneratedColumn<String>(
    'catatan',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    nama,
    nominal,
    kategoriId,
    jatuhTempo,
    hariAcuan,
    perulangan,
    tenorTotal,
    tenorDibayar,
    aktif,
    catatan,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'tagihan';
  @override
  VerificationContext validateIntegrity(
    Insertable<TagihanData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('nama')) {
      context.handle(
        _namaMeta,
        nama.isAcceptableOrUnknown(data['nama']!, _namaMeta),
      );
    } else if (isInserting) {
      context.missing(_namaMeta);
    }
    if (data.containsKey('nominal')) {
      context.handle(
        _nominalMeta,
        nominal.isAcceptableOrUnknown(data['nominal']!, _nominalMeta),
      );
    } else if (isInserting) {
      context.missing(_nominalMeta);
    }
    if (data.containsKey('kategori_id')) {
      context.handle(
        _kategoriIdMeta,
        kategoriId.isAcceptableOrUnknown(data['kategori_id']!, _kategoriIdMeta),
      );
    } else if (isInserting) {
      context.missing(_kategoriIdMeta);
    }
    if (data.containsKey('jatuh_tempo')) {
      context.handle(
        _jatuhTempoMeta,
        jatuhTempo.isAcceptableOrUnknown(data['jatuh_tempo']!, _jatuhTempoMeta),
      );
    } else if (isInserting) {
      context.missing(_jatuhTempoMeta);
    }
    if (data.containsKey('hari_acuan')) {
      context.handle(
        _hariAcuanMeta,
        hariAcuan.isAcceptableOrUnknown(data['hari_acuan']!, _hariAcuanMeta),
      );
    } else if (isInserting) {
      context.missing(_hariAcuanMeta);
    }
    if (data.containsKey('tenor_total')) {
      context.handle(
        _tenorTotalMeta,
        tenorTotal.isAcceptableOrUnknown(data['tenor_total']!, _tenorTotalMeta),
      );
    }
    if (data.containsKey('tenor_dibayar')) {
      context.handle(
        _tenorDibayarMeta,
        tenorDibayar.isAcceptableOrUnknown(
          data['tenor_dibayar']!,
          _tenorDibayarMeta,
        ),
      );
    }
    if (data.containsKey('aktif')) {
      context.handle(
        _aktifMeta,
        aktif.isAcceptableOrUnknown(data['aktif']!, _aktifMeta),
      );
    }
    if (data.containsKey('catatan')) {
      context.handle(
        _catatanMeta,
        catatan.isAcceptableOrUnknown(data['catatan']!, _catatanMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  TagihanData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TagihanData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      nama: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nama'],
      )!,
      nominal: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}nominal'],
      )!,
      kategoriId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}kategori_id'],
      )!,
      jatuhTempo: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}jatuh_tempo'],
      )!,
      hariAcuan: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}hari_acuan'],
      )!,
      perulangan: $TagihanTable.$converterperulangan.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}perulangan'],
        )!,
      ),
      tenorTotal: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}tenor_total'],
      ),
      tenorDibayar: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}tenor_dibayar'],
      )!,
      aktif: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}aktif'],
      )!,
      catatan: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}catatan'],
      )!,
    );
  }

  @override
  $TagihanTable createAlias(String alias) {
    return $TagihanTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<Perulangan, int, int> $converterperulangan =
      const EnumIndexConverter<Perulangan>(Perulangan.values);
}

class TagihanData extends DataClass implements Insertable<TagihanData> {
  final int id;
  final String nama;
  final int nominal;
  final int kategoriId;

  /// Tanggal jatuh tempo berikutnya.
  final DateTime jatuhTempo;

  /// Tanggal asli jatuh tempo (1-31). Dipakai supaya tagihan tanggal 31
  /// tetap kembali ke tanggal 31 setelah melewati bulan pendek.
  final int hariAcuan;
  final Perulangan perulangan;

  /// Khusus cicilan: jumlah total kali bayar (misal 12). Null = bukan cicilan.
  final int? tenorTotal;

  /// Khusus cicilan: sudah dibayar berapa kali.
  final int tenorDibayar;

  /// false kalau sudah lunas / selesai.
  final bool aktif;
  final String catatan;
  const TagihanData({
    required this.id,
    required this.nama,
    required this.nominal,
    required this.kategoriId,
    required this.jatuhTempo,
    required this.hariAcuan,
    required this.perulangan,
    this.tenorTotal,
    required this.tenorDibayar,
    required this.aktif,
    required this.catatan,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['nama'] = Variable<String>(nama);
    map['nominal'] = Variable<int>(nominal);
    map['kategori_id'] = Variable<int>(kategoriId);
    map['jatuh_tempo'] = Variable<DateTime>(jatuhTempo);
    map['hari_acuan'] = Variable<int>(hariAcuan);
    {
      map['perulangan'] = Variable<int>(
        $TagihanTable.$converterperulangan.toSql(perulangan),
      );
    }
    if (!nullToAbsent || tenorTotal != null) {
      map['tenor_total'] = Variable<int>(tenorTotal);
    }
    map['tenor_dibayar'] = Variable<int>(tenorDibayar);
    map['aktif'] = Variable<bool>(aktif);
    map['catatan'] = Variable<String>(catatan);
    return map;
  }

  TagihanCompanion toCompanion(bool nullToAbsent) {
    return TagihanCompanion(
      id: Value(id),
      nama: Value(nama),
      nominal: Value(nominal),
      kategoriId: Value(kategoriId),
      jatuhTempo: Value(jatuhTempo),
      hariAcuan: Value(hariAcuan),
      perulangan: Value(perulangan),
      tenorTotal: tenorTotal == null && nullToAbsent
          ? const Value.absent()
          : Value(tenorTotal),
      tenorDibayar: Value(tenorDibayar),
      aktif: Value(aktif),
      catatan: Value(catatan),
    );
  }

  factory TagihanData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TagihanData(
      id: serializer.fromJson<int>(json['id']),
      nama: serializer.fromJson<String>(json['nama']),
      nominal: serializer.fromJson<int>(json['nominal']),
      kategoriId: serializer.fromJson<int>(json['kategoriId']),
      jatuhTempo: serializer.fromJson<DateTime>(json['jatuhTempo']),
      hariAcuan: serializer.fromJson<int>(json['hariAcuan']),
      perulangan: $TagihanTable.$converterperulangan.fromJson(
        serializer.fromJson<int>(json['perulangan']),
      ),
      tenorTotal: serializer.fromJson<int?>(json['tenorTotal']),
      tenorDibayar: serializer.fromJson<int>(json['tenorDibayar']),
      aktif: serializer.fromJson<bool>(json['aktif']),
      catatan: serializer.fromJson<String>(json['catatan']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'nama': serializer.toJson<String>(nama),
      'nominal': serializer.toJson<int>(nominal),
      'kategoriId': serializer.toJson<int>(kategoriId),
      'jatuhTempo': serializer.toJson<DateTime>(jatuhTempo),
      'hariAcuan': serializer.toJson<int>(hariAcuan),
      'perulangan': serializer.toJson<int>(
        $TagihanTable.$converterperulangan.toJson(perulangan),
      ),
      'tenorTotal': serializer.toJson<int?>(tenorTotal),
      'tenorDibayar': serializer.toJson<int>(tenorDibayar),
      'aktif': serializer.toJson<bool>(aktif),
      'catatan': serializer.toJson<String>(catatan),
    };
  }

  TagihanData copyWith({
    int? id,
    String? nama,
    int? nominal,
    int? kategoriId,
    DateTime? jatuhTempo,
    int? hariAcuan,
    Perulangan? perulangan,
    Value<int?> tenorTotal = const Value.absent(),
    int? tenorDibayar,
    bool? aktif,
    String? catatan,
  }) => TagihanData(
    id: id ?? this.id,
    nama: nama ?? this.nama,
    nominal: nominal ?? this.nominal,
    kategoriId: kategoriId ?? this.kategoriId,
    jatuhTempo: jatuhTempo ?? this.jatuhTempo,
    hariAcuan: hariAcuan ?? this.hariAcuan,
    perulangan: perulangan ?? this.perulangan,
    tenorTotal: tenorTotal.present ? tenorTotal.value : this.tenorTotal,
    tenorDibayar: tenorDibayar ?? this.tenorDibayar,
    aktif: aktif ?? this.aktif,
    catatan: catatan ?? this.catatan,
  );
  TagihanData copyWithCompanion(TagihanCompanion data) {
    return TagihanData(
      id: data.id.present ? data.id.value : this.id,
      nama: data.nama.present ? data.nama.value : this.nama,
      nominal: data.nominal.present ? data.nominal.value : this.nominal,
      kategoriId: data.kategoriId.present
          ? data.kategoriId.value
          : this.kategoriId,
      jatuhTempo: data.jatuhTempo.present
          ? data.jatuhTempo.value
          : this.jatuhTempo,
      hariAcuan: data.hariAcuan.present ? data.hariAcuan.value : this.hariAcuan,
      perulangan: data.perulangan.present
          ? data.perulangan.value
          : this.perulangan,
      tenorTotal: data.tenorTotal.present
          ? data.tenorTotal.value
          : this.tenorTotal,
      tenorDibayar: data.tenorDibayar.present
          ? data.tenorDibayar.value
          : this.tenorDibayar,
      aktif: data.aktif.present ? data.aktif.value : this.aktif,
      catatan: data.catatan.present ? data.catatan.value : this.catatan,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TagihanData(')
          ..write('id: $id, ')
          ..write('nama: $nama, ')
          ..write('nominal: $nominal, ')
          ..write('kategoriId: $kategoriId, ')
          ..write('jatuhTempo: $jatuhTempo, ')
          ..write('hariAcuan: $hariAcuan, ')
          ..write('perulangan: $perulangan, ')
          ..write('tenorTotal: $tenorTotal, ')
          ..write('tenorDibayar: $tenorDibayar, ')
          ..write('aktif: $aktif, ')
          ..write('catatan: $catatan')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    nama,
    nominal,
    kategoriId,
    jatuhTempo,
    hariAcuan,
    perulangan,
    tenorTotal,
    tenorDibayar,
    aktif,
    catatan,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TagihanData &&
          other.id == this.id &&
          other.nama == this.nama &&
          other.nominal == this.nominal &&
          other.kategoriId == this.kategoriId &&
          other.jatuhTempo == this.jatuhTempo &&
          other.hariAcuan == this.hariAcuan &&
          other.perulangan == this.perulangan &&
          other.tenorTotal == this.tenorTotal &&
          other.tenorDibayar == this.tenorDibayar &&
          other.aktif == this.aktif &&
          other.catatan == this.catatan);
}

class TagihanCompanion extends UpdateCompanion<TagihanData> {
  final Value<int> id;
  final Value<String> nama;
  final Value<int> nominal;
  final Value<int> kategoriId;
  final Value<DateTime> jatuhTempo;
  final Value<int> hariAcuan;
  final Value<Perulangan> perulangan;
  final Value<int?> tenorTotal;
  final Value<int> tenorDibayar;
  final Value<bool> aktif;
  final Value<String> catatan;
  const TagihanCompanion({
    this.id = const Value.absent(),
    this.nama = const Value.absent(),
    this.nominal = const Value.absent(),
    this.kategoriId = const Value.absent(),
    this.jatuhTempo = const Value.absent(),
    this.hariAcuan = const Value.absent(),
    this.perulangan = const Value.absent(),
    this.tenorTotal = const Value.absent(),
    this.tenorDibayar = const Value.absent(),
    this.aktif = const Value.absent(),
    this.catatan = const Value.absent(),
  });
  TagihanCompanion.insert({
    this.id = const Value.absent(),
    required String nama,
    required int nominal,
    required int kategoriId,
    required DateTime jatuhTempo,
    required int hariAcuan,
    required Perulangan perulangan,
    this.tenorTotal = const Value.absent(),
    this.tenorDibayar = const Value.absent(),
    this.aktif = const Value.absent(),
    this.catatan = const Value.absent(),
  }) : nama = Value(nama),
       nominal = Value(nominal),
       kategoriId = Value(kategoriId),
       jatuhTempo = Value(jatuhTempo),
       hariAcuan = Value(hariAcuan),
       perulangan = Value(perulangan);
  static Insertable<TagihanData> custom({
    Expression<int>? id,
    Expression<String>? nama,
    Expression<int>? nominal,
    Expression<int>? kategoriId,
    Expression<DateTime>? jatuhTempo,
    Expression<int>? hariAcuan,
    Expression<int>? perulangan,
    Expression<int>? tenorTotal,
    Expression<int>? tenorDibayar,
    Expression<bool>? aktif,
    Expression<String>? catatan,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (nama != null) 'nama': nama,
      if (nominal != null) 'nominal': nominal,
      if (kategoriId != null) 'kategori_id': kategoriId,
      if (jatuhTempo != null) 'jatuh_tempo': jatuhTempo,
      if (hariAcuan != null) 'hari_acuan': hariAcuan,
      if (perulangan != null) 'perulangan': perulangan,
      if (tenorTotal != null) 'tenor_total': tenorTotal,
      if (tenorDibayar != null) 'tenor_dibayar': tenorDibayar,
      if (aktif != null) 'aktif': aktif,
      if (catatan != null) 'catatan': catatan,
    });
  }

  TagihanCompanion copyWith({
    Value<int>? id,
    Value<String>? nama,
    Value<int>? nominal,
    Value<int>? kategoriId,
    Value<DateTime>? jatuhTempo,
    Value<int>? hariAcuan,
    Value<Perulangan>? perulangan,
    Value<int?>? tenorTotal,
    Value<int>? tenorDibayar,
    Value<bool>? aktif,
    Value<String>? catatan,
  }) {
    return TagihanCompanion(
      id: id ?? this.id,
      nama: nama ?? this.nama,
      nominal: nominal ?? this.nominal,
      kategoriId: kategoriId ?? this.kategoriId,
      jatuhTempo: jatuhTempo ?? this.jatuhTempo,
      hariAcuan: hariAcuan ?? this.hariAcuan,
      perulangan: perulangan ?? this.perulangan,
      tenorTotal: tenorTotal ?? this.tenorTotal,
      tenorDibayar: tenorDibayar ?? this.tenorDibayar,
      aktif: aktif ?? this.aktif,
      catatan: catatan ?? this.catatan,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (nama.present) {
      map['nama'] = Variable<String>(nama.value);
    }
    if (nominal.present) {
      map['nominal'] = Variable<int>(nominal.value);
    }
    if (kategoriId.present) {
      map['kategori_id'] = Variable<int>(kategoriId.value);
    }
    if (jatuhTempo.present) {
      map['jatuh_tempo'] = Variable<DateTime>(jatuhTempo.value);
    }
    if (hariAcuan.present) {
      map['hari_acuan'] = Variable<int>(hariAcuan.value);
    }
    if (perulangan.present) {
      map['perulangan'] = Variable<int>(
        $TagihanTable.$converterperulangan.toSql(perulangan.value),
      );
    }
    if (tenorTotal.present) {
      map['tenor_total'] = Variable<int>(tenorTotal.value);
    }
    if (tenorDibayar.present) {
      map['tenor_dibayar'] = Variable<int>(tenorDibayar.value);
    }
    if (aktif.present) {
      map['aktif'] = Variable<bool>(aktif.value);
    }
    if (catatan.present) {
      map['catatan'] = Variable<String>(catatan.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TagihanCompanion(')
          ..write('id: $id, ')
          ..write('nama: $nama, ')
          ..write('nominal: $nominal, ')
          ..write('kategoriId: $kategoriId, ')
          ..write('jatuhTempo: $jatuhTempo, ')
          ..write('hariAcuan: $hariAcuan, ')
          ..write('perulangan: $perulangan, ')
          ..write('tenorTotal: $tenorTotal, ')
          ..write('tenorDibayar: $tenorDibayar, ')
          ..write('aktif: $aktif, ')
          ..write('catatan: $catatan')
          ..write(')'))
        .toString();
  }
}

class $PengaturanTable extends Pengaturan
    with TableInfo<$PengaturanTable, PengaturanData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PengaturanTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _kunciMeta = const VerificationMeta('kunci');
  @override
  late final GeneratedColumn<String> kunci = GeneratedColumn<String>(
    'kunci',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nilaiMeta = const VerificationMeta('nilai');
  @override
  late final GeneratedColumn<String> nilai = GeneratedColumn<String>(
    'nilai',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [kunci, nilai];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'pengaturan';
  @override
  VerificationContext validateIntegrity(
    Insertable<PengaturanData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('kunci')) {
      context.handle(
        _kunciMeta,
        kunci.isAcceptableOrUnknown(data['kunci']!, _kunciMeta),
      );
    } else if (isInserting) {
      context.missing(_kunciMeta);
    }
    if (data.containsKey('nilai')) {
      context.handle(
        _nilaiMeta,
        nilai.isAcceptableOrUnknown(data['nilai']!, _nilaiMeta),
      );
    } else if (isInserting) {
      context.missing(_nilaiMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {kunci};
  @override
  PengaturanData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PengaturanData(
      kunci: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kunci'],
      )!,
      nilai: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nilai'],
      )!,
    );
  }

  @override
  $PengaturanTable createAlias(String alias) {
    return $PengaturanTable(attachedDatabase, alias);
  }
}

class PengaturanData extends DataClass implements Insertable<PengaturanData> {
  final String kunci;
  final String nilai;
  const PengaturanData({required this.kunci, required this.nilai});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['kunci'] = Variable<String>(kunci);
    map['nilai'] = Variable<String>(nilai);
    return map;
  }

  PengaturanCompanion toCompanion(bool nullToAbsent) {
    return PengaturanCompanion(kunci: Value(kunci), nilai: Value(nilai));
  }

  factory PengaturanData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PengaturanData(
      kunci: serializer.fromJson<String>(json['kunci']),
      nilai: serializer.fromJson<String>(json['nilai']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'kunci': serializer.toJson<String>(kunci),
      'nilai': serializer.toJson<String>(nilai),
    };
  }

  PengaturanData copyWith({String? kunci, String? nilai}) =>
      PengaturanData(kunci: kunci ?? this.kunci, nilai: nilai ?? this.nilai);
  PengaturanData copyWithCompanion(PengaturanCompanion data) {
    return PengaturanData(
      kunci: data.kunci.present ? data.kunci.value : this.kunci,
      nilai: data.nilai.present ? data.nilai.value : this.nilai,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PengaturanData(')
          ..write('kunci: $kunci, ')
          ..write('nilai: $nilai')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(kunci, nilai);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PengaturanData &&
          other.kunci == this.kunci &&
          other.nilai == this.nilai);
}

class PengaturanCompanion extends UpdateCompanion<PengaturanData> {
  final Value<String> kunci;
  final Value<String> nilai;
  final Value<int> rowid;
  const PengaturanCompanion({
    this.kunci = const Value.absent(),
    this.nilai = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PengaturanCompanion.insert({
    required String kunci,
    required String nilai,
    this.rowid = const Value.absent(),
  }) : kunci = Value(kunci),
       nilai = Value(nilai);
  static Insertable<PengaturanData> custom({
    Expression<String>? kunci,
    Expression<String>? nilai,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (kunci != null) 'kunci': kunci,
      if (nilai != null) 'nilai': nilai,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PengaturanCompanion copyWith({
    Value<String>? kunci,
    Value<String>? nilai,
    Value<int>? rowid,
  }) {
    return PengaturanCompanion(
      kunci: kunci ?? this.kunci,
      nilai: nilai ?? this.nilai,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (kunci.present) {
      map['kunci'] = Variable<String>(kunci.value);
    }
    if (nilai.present) {
      map['nilai'] = Variable<String>(nilai.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PengaturanCompanion(')
          ..write('kunci: $kunci, ')
          ..write('nilai: $nilai, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AnggaranTable extends Anggaran
    with TableInfo<$AnggaranTable, AnggaranData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AnggaranTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _kategoriIdMeta = const VerificationMeta(
    'kategoriId',
  );
  @override
  late final GeneratedColumn<int> kategoriId = GeneratedColumn<int>(
    'kategori_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES kategori (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _nominalMeta = const VerificationMeta(
    'nominal',
  );
  @override
  late final GeneratedColumn<int> nominal = GeneratedColumn<int>(
    'nominal',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [kategoriId, nominal];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'anggaran';
  @override
  VerificationContext validateIntegrity(
    Insertable<AnggaranData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('kategori_id')) {
      context.handle(
        _kategoriIdMeta,
        kategoriId.isAcceptableOrUnknown(data['kategori_id']!, _kategoriIdMeta),
      );
    }
    if (data.containsKey('nominal')) {
      context.handle(
        _nominalMeta,
        nominal.isAcceptableOrUnknown(data['nominal']!, _nominalMeta),
      );
    } else if (isInserting) {
      context.missing(_nominalMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {kategoriId};
  @override
  AnggaranData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AnggaranData(
      kategoriId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}kategori_id'],
      )!,
      nominal: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}nominal'],
      )!,
    );
  }

  @override
  $AnggaranTable createAlias(String alias) {
    return $AnggaranTable(attachedDatabase, alias);
  }
}

class AnggaranData extends DataClass implements Insertable<AnggaranData> {
  final int kategoriId;

  /// Batas per bulan dalam Rupiah.
  final int nominal;
  const AnggaranData({required this.kategoriId, required this.nominal});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['kategori_id'] = Variable<int>(kategoriId);
    map['nominal'] = Variable<int>(nominal);
    return map;
  }

  AnggaranCompanion toCompanion(bool nullToAbsent) {
    return AnggaranCompanion(
      kategoriId: Value(kategoriId),
      nominal: Value(nominal),
    );
  }

  factory AnggaranData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AnggaranData(
      kategoriId: serializer.fromJson<int>(json['kategoriId']),
      nominal: serializer.fromJson<int>(json['nominal']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'kategoriId': serializer.toJson<int>(kategoriId),
      'nominal': serializer.toJson<int>(nominal),
    };
  }

  AnggaranData copyWith({int? kategoriId, int? nominal}) => AnggaranData(
    kategoriId: kategoriId ?? this.kategoriId,
    nominal: nominal ?? this.nominal,
  );
  AnggaranData copyWithCompanion(AnggaranCompanion data) {
    return AnggaranData(
      kategoriId: data.kategoriId.present
          ? data.kategoriId.value
          : this.kategoriId,
      nominal: data.nominal.present ? data.nominal.value : this.nominal,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AnggaranData(')
          ..write('kategoriId: $kategoriId, ')
          ..write('nominal: $nominal')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(kategoriId, nominal);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AnggaranData &&
          other.kategoriId == this.kategoriId &&
          other.nominal == this.nominal);
}

class AnggaranCompanion extends UpdateCompanion<AnggaranData> {
  final Value<int> kategoriId;
  final Value<int> nominal;
  const AnggaranCompanion({
    this.kategoriId = const Value.absent(),
    this.nominal = const Value.absent(),
  });
  AnggaranCompanion.insert({
    this.kategoriId = const Value.absent(),
    required int nominal,
  }) : nominal = Value(nominal);
  static Insertable<AnggaranData> custom({
    Expression<int>? kategoriId,
    Expression<int>? nominal,
  }) {
    return RawValuesInsertable({
      if (kategoriId != null) 'kategori_id': kategoriId,
      if (nominal != null) 'nominal': nominal,
    });
  }

  AnggaranCompanion copyWith({Value<int>? kategoriId, Value<int>? nominal}) {
    return AnggaranCompanion(
      kategoriId: kategoriId ?? this.kategoriId,
      nominal: nominal ?? this.nominal,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (kategoriId.present) {
      map['kategori_id'] = Variable<int>(kategoriId.value);
    }
    if (nominal.present) {
      map['nominal'] = Variable<int>(nominal.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AnggaranCompanion(')
          ..write('kategoriId: $kategoriId, ')
          ..write('nominal: $nominal')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $KategoriTable kategori = $KategoriTable(this);
  late final $TransaksiTable transaksi = $TransaksiTable(this);
  late final $TagihanTable tagihan = $TagihanTable(this);
  late final $PengaturanTable pengaturan = $PengaturanTable(this);
  late final $AnggaranTable anggaran = $AnggaranTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    kategori,
    transaksi,
    tagihan,
    pengaturan,
    anggaran,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'kategori',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('anggaran', kind: UpdateKind.delete)],
    ),
  ]);
}

typedef $$KategoriTableCreateCompanionBuilder = KategoriCompanion Function({
  Value<int> id,
  required String nama,
  Value<String> ikon,
  required int warna,
  required JenisTransaksi jenis,
  Value<bool> bawaan,
  Value<int> urutan,
});
typedef $$KategoriTableUpdateCompanionBuilder = KategoriCompanion Function({
  Value<int> id,
  Value<String> nama,
  Value<String> ikon,
  Value<int> warna,
  Value<JenisTransaksi> jenis,
  Value<bool> bawaan,
  Value<int> urutan,
});

final class $$KategoriTableReferences
    extends BaseReferences<_$AppDatabase, $KategoriTable, KategoriData> {
  $$KategoriTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$TransaksiTable, List<TransaksiData>>
  _transaksiRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.transaksi,
    aliasName: 'kategori__id__transaksi__kategori_id',
  );

  $$TransaksiTableProcessedTableManager get transaksiRefs {
    final manager = $$TransaksiTableTableManager(
      $_db,
      $_db.transaksi,
    ).filter((f) => f.kategoriId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_transaksiRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$TagihanTable, List<TagihanData>>
  _tagihanRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.tagihan,
    aliasName: 'kategori__id__tagihan__kategori_id',
  );

  $$TagihanTableProcessedTableManager get tagihanRefs {
    final manager = $$TagihanTableTableManager(
      $_db,
      $_db.tagihan,
    ).filter((f) => f.kategoriId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_tagihanRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$AnggaranTable, List<AnggaranData>>
  _anggaranRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.anggaran,
    aliasName: 'kategori__id__anggaran__kategori_id',
  );

  $$AnggaranTableProcessedTableManager get anggaranRefs {
    final manager = $$AnggaranTableTableManager(
      $_db,
      $_db.anggaran,
    ).filter((f) => f.kategoriId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_anggaranRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$KategoriTableFilterComposer
    extends Composer<_$AppDatabase, $KategoriTable> {
  $$KategoriTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nama => $composableBuilder(
    column: $table.nama,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ikon => $composableBuilder(
    column: $table.ikon,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get warna => $composableBuilder(
    column: $table.warna,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<JenisTransaksi, JenisTransaksi, int>
  get jenis => $composableBuilder(
    column: $table.jenis,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<bool> get bawaan => $composableBuilder(
    column: $table.bawaan,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get urutan => $composableBuilder(
    column: $table.urutan,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> transaksiRefs(
    Expression<bool> Function($$TransaksiTableFilterComposer f) f,
  ) {
    final $$TransaksiTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.transaksi,
      getReferencedColumn: (t) => t.kategoriId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TransaksiTableFilterComposer(
            $db: $db,
            $table: $db.transaksi,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> tagihanRefs(
    Expression<bool> Function($$TagihanTableFilterComposer f) f,
  ) {
    final $$TagihanTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.tagihan,
      getReferencedColumn: (t) => t.kategoriId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TagihanTableFilterComposer(
            $db: $db,
            $table: $db.tagihan,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> anggaranRefs(
    Expression<bool> Function($$AnggaranTableFilterComposer f) f,
  ) {
    final $$AnggaranTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.anggaran,
      getReferencedColumn: (t) => t.kategoriId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AnggaranTableFilterComposer(
            $db: $db,
            $table: $db.anggaran,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$KategoriTableOrderingComposer
    extends Composer<_$AppDatabase, $KategoriTable> {
  $$KategoriTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nama => $composableBuilder(
    column: $table.nama,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ikon => $composableBuilder(
    column: $table.ikon,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get warna => $composableBuilder(
    column: $table.warna,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get jenis => $composableBuilder(
    column: $table.jenis,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get bawaan => $composableBuilder(
    column: $table.bawaan,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get urutan => $composableBuilder(
    column: $table.urutan,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$KategoriTableAnnotationComposer
    extends Composer<_$AppDatabase, $KategoriTable> {
  $$KategoriTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get nama =>
      $composableBuilder(column: $table.nama, builder: (column) => column);

  GeneratedColumn<String> get ikon =>
      $composableBuilder(column: $table.ikon, builder: (column) => column);

  GeneratedColumn<int> get warna =>
      $composableBuilder(column: $table.warna, builder: (column) => column);

  GeneratedColumnWithTypeConverter<JenisTransaksi, int> get jenis =>
      $composableBuilder(column: $table.jenis, builder: (column) => column);

  GeneratedColumn<bool> get bawaan =>
      $composableBuilder(column: $table.bawaan, builder: (column) => column);

  GeneratedColumn<int> get urutan =>
      $composableBuilder(column: $table.urutan, builder: (column) => column);

  Expression<T> transaksiRefs<T extends Object>(
    Expression<T> Function($$TransaksiTableAnnotationComposer a) f,
  ) {
    final $$TransaksiTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.transaksi,
      getReferencedColumn: (t) => t.kategoriId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TransaksiTableAnnotationComposer(
            $db: $db,
            $table: $db.transaksi,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> tagihanRefs<T extends Object>(
    Expression<T> Function($$TagihanTableAnnotationComposer a) f,
  ) {
    final $$TagihanTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.tagihan,
      getReferencedColumn: (t) => t.kategoriId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TagihanTableAnnotationComposer(
            $db: $db,
            $table: $db.tagihan,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> anggaranRefs<T extends Object>(
    Expression<T> Function($$AnggaranTableAnnotationComposer a) f,
  ) {
    final $$AnggaranTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.anggaran,
      getReferencedColumn: (t) => t.kategoriId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AnggaranTableAnnotationComposer(
            $db: $db,
            $table: $db.anggaran,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$KategoriTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $KategoriTable,
          KategoriData,
          $$KategoriTableFilterComposer,
          $$KategoriTableOrderingComposer,
          $$KategoriTableAnnotationComposer,
          $$KategoriTableCreateCompanionBuilder,
          $$KategoriTableUpdateCompanionBuilder,
          (KategoriData, $$KategoriTableReferences),
          KategoriData,
          PrefetchHooks Function({
            bool transaksiRefs,
            bool tagihanRefs,
            bool anggaranRefs,
          })
        > {
  $$KategoriTableTableManager(_$AppDatabase db, $KategoriTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$KategoriTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$KategoriTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$KategoriTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> nama = const Value.absent(),
                Value<String> ikon = const Value.absent(),
                Value<int> warna = const Value.absent(),
                Value<JenisTransaksi> jenis = const Value.absent(),
                Value<bool> bawaan = const Value.absent(),
                Value<int> urutan = const Value.absent(),
              }) => KategoriCompanion(
                id: id,
                nama: nama,
                ikon: ikon,
                warna: warna,
                jenis: jenis,
                bawaan: bawaan,
                urutan: urutan,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String nama,
                Value<String> ikon = const Value.absent(),
                required int warna,
                required JenisTransaksi jenis,
                Value<bool> bawaan = const Value.absent(),
                Value<int> urutan = const Value.absent(),
              }) => KategoriCompanion.insert(
                id: id,
                nama: nama,
                ikon: ikon,
                warna: warna,
                jenis: jenis,
                bawaan: bawaan,
                urutan: urutan,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$KategoriTable, KategoriData>(table),
                  $$KategoriTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                transaksiRefs = false,
                tagihanRefs = false,
                anggaranRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (transaksiRefs) db.transaksi,
                    if (tagihanRefs) db.tagihan,
                    if (anggaranRefs) db.anggaran,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (transaksiRefs)
                        await $_getPrefetchedDataByColumns<
                          KategoriData,
                          $KategoriTable,
                          TransaksiData,
                          $TransaksiTable
                        >(
                          currentTable: table,
                          referencedTable: $$KategoriTableReferences
                              ._transaksiRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$KategoriTableReferences(
                                db,
                                table,
                                p0,
                              ).transaksiRefs,
                          currentColumn: 'id',
                          referencedColumn: 'kategori_id',
                          typedResults: items,
                        ),
                      if (tagihanRefs)
                        await $_getPrefetchedDataByColumns<
                          KategoriData,
                          $KategoriTable,
                          TagihanData,
                          $TagihanTable
                        >(
                          currentTable: table,
                          referencedTable: $$KategoriTableReferences
                              ._tagihanRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$KategoriTableReferences(
                                db,
                                table,
                                p0,
                              ).tagihanRefs,
                          currentColumn: 'id',
                          referencedColumn: 'kategori_id',
                          typedResults: items,
                        ),
                      if (anggaranRefs)
                        await $_getPrefetchedDataByColumns<
                          KategoriData,
                          $KategoriTable,
                          AnggaranData,
                          $AnggaranTable
                        >(
                          currentTable: table,
                          referencedTable: $$KategoriTableReferences
                              ._anggaranRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$KategoriTableReferences(
                                db,
                                table,
                                p0,
                              ).anggaranRefs,
                          currentColumn: 'id',
                          referencedColumn: 'kategori_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$KategoriTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $KategoriTable,
      KategoriData,
      $$KategoriTableFilterComposer,
      $$KategoriTableOrderingComposer,
      $$KategoriTableAnnotationComposer,
      $$KategoriTableCreateCompanionBuilder,
      $$KategoriTableUpdateCompanionBuilder,
      (KategoriData, $$KategoriTableReferences),
      KategoriData,
      PrefetchHooks Function({
        bool transaksiRefs,
        bool tagihanRefs,
        bool anggaranRefs,
      })
    >;
typedef $$TransaksiTableCreateCompanionBuilder = TransaksiCompanion Function({
  Value<int> id,
  required JenisTransaksi jenis,
  required int nominal,
  required int kategoriId,
  Value<String> catatan,
  required DateTime tanggal,
  Value<int?> tagihanId,
  Value<DateTime> dibuatPada,
});
typedef $$TransaksiTableUpdateCompanionBuilder = TransaksiCompanion Function({
  Value<int> id,
  Value<JenisTransaksi> jenis,
  Value<int> nominal,
  Value<int> kategoriId,
  Value<String> catatan,
  Value<DateTime> tanggal,
  Value<int?> tagihanId,
  Value<DateTime> dibuatPada,
});

final class $$TransaksiTableReferences
    extends BaseReferences<_$AppDatabase, $TransaksiTable, TransaksiData> {
  $$TransaksiTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $KategoriTable _kategoriIdTable(_$AppDatabase db) =>
      db.kategori.createAlias('transaksi__kategori_id__kategori__id');

  $$KategoriTableProcessedTableManager get kategoriId {
    final $_column = $_itemColumn<int>('kategori_id')!;

    final manager = $$KategoriTableTableManager(
      $_db,
      $_db.kategori,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_kategoriIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$TransaksiTableFilterComposer
    extends Composer<_$AppDatabase, $TransaksiTable> {
  $$TransaksiTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<JenisTransaksi, JenisTransaksi, int>
  get jenis => $composableBuilder(
    column: $table.jenis,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<int> get nominal => $composableBuilder(
    column: $table.nominal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get catatan => $composableBuilder(
    column: $table.catatan,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get tanggal => $composableBuilder(
    column: $table.tanggal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get tagihanId => $composableBuilder(
    column: $table.tagihanId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get dibuatPada => $composableBuilder(
    column: $table.dibuatPada,
    builder: (column) => ColumnFilters(column),
  );

  $$KategoriTableFilterComposer get kategoriId {
    final $$KategoriTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.kategoriId,
      referencedTable: $db.kategori,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$KategoriTableFilterComposer(
            $db: $db,
            $table: $db.kategori,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TransaksiTableOrderingComposer
    extends Composer<_$AppDatabase, $TransaksiTable> {
  $$TransaksiTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get jenis => $composableBuilder(
    column: $table.jenis,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get nominal => $composableBuilder(
    column: $table.nominal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get catatan => $composableBuilder(
    column: $table.catatan,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get tanggal => $composableBuilder(
    column: $table.tanggal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get tagihanId => $composableBuilder(
    column: $table.tagihanId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get dibuatPada => $composableBuilder(
    column: $table.dibuatPada,
    builder: (column) => ColumnOrderings(column),
  );

  $$KategoriTableOrderingComposer get kategoriId {
    final $$KategoriTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.kategoriId,
      referencedTable: $db.kategori,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$KategoriTableOrderingComposer(
            $db: $db,
            $table: $db.kategori,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TransaksiTableAnnotationComposer
    extends Composer<_$AppDatabase, $TransaksiTable> {
  $$TransaksiTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumnWithTypeConverter<JenisTransaksi, int> get jenis =>
      $composableBuilder(column: $table.jenis, builder: (column) => column);

  GeneratedColumn<int> get nominal =>
      $composableBuilder(column: $table.nominal, builder: (column) => column);

  GeneratedColumn<String> get catatan =>
      $composableBuilder(column: $table.catatan, builder: (column) => column);

  GeneratedColumn<DateTime> get tanggal =>
      $composableBuilder(column: $table.tanggal, builder: (column) => column);

  GeneratedColumn<int> get tagihanId =>
      $composableBuilder(column: $table.tagihanId, builder: (column) => column);

  GeneratedColumn<DateTime> get dibuatPada => $composableBuilder(
    column: $table.dibuatPada,
    builder: (column) => column,
  );

  $$KategoriTableAnnotationComposer get kategoriId {
    final $$KategoriTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.kategoriId,
      referencedTable: $db.kategori,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$KategoriTableAnnotationComposer(
            $db: $db,
            $table: $db.kategori,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TransaksiTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TransaksiTable,
          TransaksiData,
          $$TransaksiTableFilterComposer,
          $$TransaksiTableOrderingComposer,
          $$TransaksiTableAnnotationComposer,
          $$TransaksiTableCreateCompanionBuilder,
          $$TransaksiTableUpdateCompanionBuilder,
          (TransaksiData, $$TransaksiTableReferences),
          TransaksiData,
          PrefetchHooks Function({bool kategoriId})
        > {
  $$TransaksiTableTableManager(_$AppDatabase db, $TransaksiTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TransaksiTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TransaksiTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TransaksiTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<JenisTransaksi> jenis = const Value.absent(),
                Value<int> nominal = const Value.absent(),
                Value<int> kategoriId = const Value.absent(),
                Value<String> catatan = const Value.absent(),
                Value<DateTime> tanggal = const Value.absent(),
                Value<int?> tagihanId = const Value.absent(),
                Value<DateTime> dibuatPada = const Value.absent(),
              }) => TransaksiCompanion(
                id: id,
                jenis: jenis,
                nominal: nominal,
                kategoriId: kategoriId,
                catatan: catatan,
                tanggal: tanggal,
                tagihanId: tagihanId,
                dibuatPada: dibuatPada,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required JenisTransaksi jenis,
                required int nominal,
                required int kategoriId,
                Value<String> catatan = const Value.absent(),
                required DateTime tanggal,
                Value<int?> tagihanId = const Value.absent(),
                Value<DateTime> dibuatPada = const Value.absent(),
              }) => TransaksiCompanion.insert(
                id: id,
                jenis: jenis,
                nominal: nominal,
                kategoriId: kategoriId,
                catatan: catatan,
                tanggal: tanggal,
                tagihanId: tagihanId,
                dibuatPada: dibuatPada,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TransaksiTable, TransaksiData>(table),
                  $$TransaksiTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({kategoriId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (kategoriId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.kategoriId,
                        referencedTable: $$TransaksiTableReferences
                            ._kategoriIdTable(db),
                        referencedColumn: $$TransaksiTableReferences
                            ._kategoriIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$TransaksiTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TransaksiTable,
      TransaksiData,
      $$TransaksiTableFilterComposer,
      $$TransaksiTableOrderingComposer,
      $$TransaksiTableAnnotationComposer,
      $$TransaksiTableCreateCompanionBuilder,
      $$TransaksiTableUpdateCompanionBuilder,
      (TransaksiData, $$TransaksiTableReferences),
      TransaksiData,
      PrefetchHooks Function({bool kategoriId})
    >;
typedef $$TagihanTableCreateCompanionBuilder = TagihanCompanion Function({
  Value<int> id,
  required String nama,
  required int nominal,
  required int kategoriId,
  required DateTime jatuhTempo,
  required int hariAcuan,
  required Perulangan perulangan,
  Value<int?> tenorTotal,
  Value<int> tenorDibayar,
  Value<bool> aktif,
  Value<String> catatan,
});
typedef $$TagihanTableUpdateCompanionBuilder = TagihanCompanion Function({
  Value<int> id,
  Value<String> nama,
  Value<int> nominal,
  Value<int> kategoriId,
  Value<DateTime> jatuhTempo,
  Value<int> hariAcuan,
  Value<Perulangan> perulangan,
  Value<int?> tenorTotal,
  Value<int> tenorDibayar,
  Value<bool> aktif,
  Value<String> catatan,
});

final class $$TagihanTableReferences
    extends BaseReferences<_$AppDatabase, $TagihanTable, TagihanData> {
  $$TagihanTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $KategoriTable _kategoriIdTable(_$AppDatabase db) =>
      db.kategori.createAlias('tagihan__kategori_id__kategori__id');

  $$KategoriTableProcessedTableManager get kategoriId {
    final $_column = $_itemColumn<int>('kategori_id')!;

    final manager = $$KategoriTableTableManager(
      $_db,
      $_db.kategori,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_kategoriIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$TagihanTableFilterComposer
    extends Composer<_$AppDatabase, $TagihanTable> {
  $$TagihanTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nama => $composableBuilder(
    column: $table.nama,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get nominal => $composableBuilder(
    column: $table.nominal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get jatuhTempo => $composableBuilder(
    column: $table.jatuhTempo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get hariAcuan => $composableBuilder(
    column: $table.hariAcuan,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<Perulangan, Perulangan, int> get perulangan =>
      $composableBuilder(
        column: $table.perulangan,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<int> get tenorTotal => $composableBuilder(
    column: $table.tenorTotal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get tenorDibayar => $composableBuilder(
    column: $table.tenorDibayar,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get aktif => $composableBuilder(
    column: $table.aktif,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get catatan => $composableBuilder(
    column: $table.catatan,
    builder: (column) => ColumnFilters(column),
  );

  $$KategoriTableFilterComposer get kategoriId {
    final $$KategoriTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.kategoriId,
      referencedTable: $db.kategori,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$KategoriTableFilterComposer(
            $db: $db,
            $table: $db.kategori,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TagihanTableOrderingComposer
    extends Composer<_$AppDatabase, $TagihanTable> {
  $$TagihanTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nama => $composableBuilder(
    column: $table.nama,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get nominal => $composableBuilder(
    column: $table.nominal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get jatuhTempo => $composableBuilder(
    column: $table.jatuhTempo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get hariAcuan => $composableBuilder(
    column: $table.hariAcuan,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get perulangan => $composableBuilder(
    column: $table.perulangan,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get tenorTotal => $composableBuilder(
    column: $table.tenorTotal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get tenorDibayar => $composableBuilder(
    column: $table.tenorDibayar,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get aktif => $composableBuilder(
    column: $table.aktif,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get catatan => $composableBuilder(
    column: $table.catatan,
    builder: (column) => ColumnOrderings(column),
  );

  $$KategoriTableOrderingComposer get kategoriId {
    final $$KategoriTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.kategoriId,
      referencedTable: $db.kategori,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$KategoriTableOrderingComposer(
            $db: $db,
            $table: $db.kategori,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TagihanTableAnnotationComposer
    extends Composer<_$AppDatabase, $TagihanTable> {
  $$TagihanTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get nama =>
      $composableBuilder(column: $table.nama, builder: (column) => column);

  GeneratedColumn<int> get nominal =>
      $composableBuilder(column: $table.nominal, builder: (column) => column);

  GeneratedColumn<DateTime> get jatuhTempo => $composableBuilder(
    column: $table.jatuhTempo,
    builder: (column) => column,
  );

  GeneratedColumn<int> get hariAcuan =>
      $composableBuilder(column: $table.hariAcuan, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Perulangan, int> get perulangan =>
      $composableBuilder(
        column: $table.perulangan,
        builder: (column) => column,
      );

  GeneratedColumn<int> get tenorTotal => $composableBuilder(
    column: $table.tenorTotal,
    builder: (column) => column,
  );

  GeneratedColumn<int> get tenorDibayar => $composableBuilder(
    column: $table.tenorDibayar,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get aktif =>
      $composableBuilder(column: $table.aktif, builder: (column) => column);

  GeneratedColumn<String> get catatan =>
      $composableBuilder(column: $table.catatan, builder: (column) => column);

  $$KategoriTableAnnotationComposer get kategoriId {
    final $$KategoriTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.kategoriId,
      referencedTable: $db.kategori,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$KategoriTableAnnotationComposer(
            $db: $db,
            $table: $db.kategori,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TagihanTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TagihanTable,
          TagihanData,
          $$TagihanTableFilterComposer,
          $$TagihanTableOrderingComposer,
          $$TagihanTableAnnotationComposer,
          $$TagihanTableCreateCompanionBuilder,
          $$TagihanTableUpdateCompanionBuilder,
          (TagihanData, $$TagihanTableReferences),
          TagihanData,
          PrefetchHooks Function({bool kategoriId})
        > {
  $$TagihanTableTableManager(_$AppDatabase db, $TagihanTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TagihanTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TagihanTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TagihanTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> nama = const Value.absent(),
                Value<int> nominal = const Value.absent(),
                Value<int> kategoriId = const Value.absent(),
                Value<DateTime> jatuhTempo = const Value.absent(),
                Value<int> hariAcuan = const Value.absent(),
                Value<Perulangan> perulangan = const Value.absent(),
                Value<int?> tenorTotal = const Value.absent(),
                Value<int> tenorDibayar = const Value.absent(),
                Value<bool> aktif = const Value.absent(),
                Value<String> catatan = const Value.absent(),
              }) => TagihanCompanion(
                id: id,
                nama: nama,
                nominal: nominal,
                kategoriId: kategoriId,
                jatuhTempo: jatuhTempo,
                hariAcuan: hariAcuan,
                perulangan: perulangan,
                tenorTotal: tenorTotal,
                tenorDibayar: tenorDibayar,
                aktif: aktif,
                catatan: catatan,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String nama,
                required int nominal,
                required int kategoriId,
                required DateTime jatuhTempo,
                required int hariAcuan,
                required Perulangan perulangan,
                Value<int?> tenorTotal = const Value.absent(),
                Value<int> tenorDibayar = const Value.absent(),
                Value<bool> aktif = const Value.absent(),
                Value<String> catatan = const Value.absent(),
              }) => TagihanCompanion.insert(
                id: id,
                nama: nama,
                nominal: nominal,
                kategoriId: kategoriId,
                jatuhTempo: jatuhTempo,
                hariAcuan: hariAcuan,
                perulangan: perulangan,
                tenorTotal: tenorTotal,
                tenorDibayar: tenorDibayar,
                aktif: aktif,
                catatan: catatan,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TagihanTable, TagihanData>(table),
                  $$TagihanTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({kategoriId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (kategoriId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.kategoriId,
                        referencedTable: $$TagihanTableReferences
                            ._kategoriIdTable(db),
                        referencedColumn: $$TagihanTableReferences
                            ._kategoriIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$TagihanTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TagihanTable,
      TagihanData,
      $$TagihanTableFilterComposer,
      $$TagihanTableOrderingComposer,
      $$TagihanTableAnnotationComposer,
      $$TagihanTableCreateCompanionBuilder,
      $$TagihanTableUpdateCompanionBuilder,
      (TagihanData, $$TagihanTableReferences),
      TagihanData,
      PrefetchHooks Function({bool kategoriId})
    >;
typedef $$PengaturanTableCreateCompanionBuilder = PengaturanCompanion Function({
  required String kunci,
  required String nilai,
  Value<int> rowid,
});
typedef $$PengaturanTableUpdateCompanionBuilder = PengaturanCompanion Function({
  Value<String> kunci,
  Value<String> nilai,
  Value<int> rowid,
});

class $$PengaturanTableFilterComposer
    extends Composer<_$AppDatabase, $PengaturanTable> {
  $$PengaturanTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get kunci => $composableBuilder(
    column: $table.kunci,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nilai => $composableBuilder(
    column: $table.nilai,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PengaturanTableOrderingComposer
    extends Composer<_$AppDatabase, $PengaturanTable> {
  $$PengaturanTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get kunci => $composableBuilder(
    column: $table.kunci,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nilai => $composableBuilder(
    column: $table.nilai,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PengaturanTableAnnotationComposer
    extends Composer<_$AppDatabase, $PengaturanTable> {
  $$PengaturanTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get kunci =>
      $composableBuilder(column: $table.kunci, builder: (column) => column);

  GeneratedColumn<String> get nilai =>
      $composableBuilder(column: $table.nilai, builder: (column) => column);
}

class $$PengaturanTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PengaturanTable,
          PengaturanData,
          $$PengaturanTableFilterComposer,
          $$PengaturanTableOrderingComposer,
          $$PengaturanTableAnnotationComposer,
          $$PengaturanTableCreateCompanionBuilder,
          $$PengaturanTableUpdateCompanionBuilder,
          (
            PengaturanData,
            BaseReferences<_$AppDatabase, $PengaturanTable, PengaturanData>,
          ),
          PengaturanData,
          PrefetchHooks Function()
        > {
  $$PengaturanTableTableManager(_$AppDatabase db, $PengaturanTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PengaturanTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PengaturanTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PengaturanTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> kunci = const Value.absent(),
            Value<String> nilai = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => PengaturanCompanion(kunci: kunci, nilai: nilai, rowid: rowid),
          createCompanionCallback:
              ({
                required String kunci,
                required String nilai,
                Value<int> rowid = const Value.absent(),
              }) => PengaturanCompanion.insert(
                kunci: kunci,
                nilai: nilai,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PengaturanTable, PengaturanData>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $PengaturanTable,
                    PengaturanData
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PengaturanTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PengaturanTable,
      PengaturanData,
      $$PengaturanTableFilterComposer,
      $$PengaturanTableOrderingComposer,
      $$PengaturanTableAnnotationComposer,
      $$PengaturanTableCreateCompanionBuilder,
      $$PengaturanTableUpdateCompanionBuilder,
      (
        PengaturanData,
        BaseReferences<_$AppDatabase, $PengaturanTable, PengaturanData>,
      ),
      PengaturanData,
      PrefetchHooks Function()
    >;
typedef $$AnggaranTableCreateCompanionBuilder = AnggaranCompanion Function({
  Value<int> kategoriId,
  required int nominal,
});
typedef $$AnggaranTableUpdateCompanionBuilder = AnggaranCompanion Function({
  Value<int> kategoriId,
  Value<int> nominal,
});

final class $$AnggaranTableReferences
    extends BaseReferences<_$AppDatabase, $AnggaranTable, AnggaranData> {
  $$AnggaranTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $KategoriTable _kategoriIdTable(_$AppDatabase db) =>
      db.kategori.createAlias('anggaran__kategori_id__kategori__id');

  $$KategoriTableProcessedTableManager get kategoriId {
    final $_column = $_itemColumn<int>('kategori_id')!;

    final manager = $$KategoriTableTableManager(
      $_db,
      $_db.kategori,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_kategoriIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$AnggaranTableFilterComposer
    extends Composer<_$AppDatabase, $AnggaranTable> {
  $$AnggaranTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get nominal => $composableBuilder(
    column: $table.nominal,
    builder: (column) => ColumnFilters(column),
  );

  $$KategoriTableFilterComposer get kategoriId {
    final $$KategoriTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.kategoriId,
      referencedTable: $db.kategori,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$KategoriTableFilterComposer(
            $db: $db,
            $table: $db.kategori,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AnggaranTableOrderingComposer
    extends Composer<_$AppDatabase, $AnggaranTable> {
  $$AnggaranTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get nominal => $composableBuilder(
    column: $table.nominal,
    builder: (column) => ColumnOrderings(column),
  );

  $$KategoriTableOrderingComposer get kategoriId {
    final $$KategoriTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.kategoriId,
      referencedTable: $db.kategori,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$KategoriTableOrderingComposer(
            $db: $db,
            $table: $db.kategori,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AnggaranTableAnnotationComposer
    extends Composer<_$AppDatabase, $AnggaranTable> {
  $$AnggaranTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get nominal =>
      $composableBuilder(column: $table.nominal, builder: (column) => column);

  $$KategoriTableAnnotationComposer get kategoriId {
    final $$KategoriTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.kategoriId,
      referencedTable: $db.kategori,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$KategoriTableAnnotationComposer(
            $db: $db,
            $table: $db.kategori,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AnggaranTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AnggaranTable,
          AnggaranData,
          $$AnggaranTableFilterComposer,
          $$AnggaranTableOrderingComposer,
          $$AnggaranTableAnnotationComposer,
          $$AnggaranTableCreateCompanionBuilder,
          $$AnggaranTableUpdateCompanionBuilder,
          (AnggaranData, $$AnggaranTableReferences),
          AnggaranData,
          PrefetchHooks Function({bool kategoriId})
        > {
  $$AnggaranTableTableManager(_$AppDatabase db, $AnggaranTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AnggaranTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AnggaranTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AnggaranTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> kategoriId = const Value.absent(),
            Value<int> nominal = const Value.absent(),
          }) => AnggaranCompanion(kategoriId: kategoriId, nominal: nominal),
          createCompanionCallback:
              ({
                Value<int> kategoriId = const Value.absent(),
                required int nominal,
              }) => AnggaranCompanion.insert(
                kategoriId: kategoriId,
                nominal: nominal,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AnggaranTable, AnggaranData>(table),
                  $$AnggaranTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({kategoriId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (kategoriId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.kategoriId,
                        referencedTable: $$AnggaranTableReferences
                            ._kategoriIdTable(db),
                        referencedColumn: $$AnggaranTableReferences
                            ._kategoriIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$AnggaranTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AnggaranTable,
      AnggaranData,
      $$AnggaranTableFilterComposer,
      $$AnggaranTableOrderingComposer,
      $$AnggaranTableAnnotationComposer,
      $$AnggaranTableCreateCompanionBuilder,
      $$AnggaranTableUpdateCompanionBuilder,
      (AnggaranData, $$AnggaranTableReferences),
      AnggaranData,
      PrefetchHooks Function({bool kategoriId})
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$KategoriTableTableManager get kategori =>
      $$KategoriTableTableManager(_db, _db.kategori);
  $$TransaksiTableTableManager get transaksi =>
      $$TransaksiTableTableManager(_db, _db.transaksi);
  $$TagihanTableTableManager get tagihan =>
      $$TagihanTableTableManager(_db, _db.tagihan);
  $$PengaturanTableTableManager get pengaturan =>
      $$PengaturanTableTableManager(_db, _db.pengaturan);
  $$AnggaranTableTableManager get anggaran =>
      $$AnggaranTableTableManager(_db, _db.anggaran);
}
