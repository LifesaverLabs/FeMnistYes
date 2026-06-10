// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'drift_database.dart';

// ignore_for_file: type=lint
class $UsersTable extends Users with TableInfo<$UsersTable, User> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $UsersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
    'user_id',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 8,
      maxTextLength: 64,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _globalUserIdMeta = const VerificationMeta(
    'globalUserId',
  );
  @override
  late final GeneratedColumn<int> globalUserId = GeneratedColumn<int>(
    'global_user_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _userStateMeta = const VerificationMeta(
    'userState',
  );
  @override
  late final GeneratedColumn<String> userState = GeneratedColumn<String>(
    'user_state',
    aliasedName,
    false,
    check: () => const CustomExpression(
      "user_state IN ('ACTIVE', 'INACTIVE', 'SUSPENDED', 'PENDING_VERIFICATION', 'DELETED')",
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _firstNameMeta = const VerificationMeta(
    'firstName',
  );
  @override
  late final GeneratedColumn<String> firstName = GeneratedColumn<String>(
    'first_name',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 50,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lastNameMeta = const VerificationMeta(
    'lastName',
  );
  @override
  late final GeneratedColumn<String> lastName = GeneratedColumn<String>(
    'last_name',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 50,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _displayNameMeta = const VerificationMeta(
    'displayName',
  );
  @override
  late final GeneratedColumn<String> displayName = GeneratedColumn<String>(
    'display_name',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 50,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ageMeta = const VerificationMeta('age');
  @override
  late final GeneratedColumn<int> age = GeneratedColumn<int>(
    'age',
    aliasedName,
    false,
    check: () => const CustomExpression('age >= 18 AND age <= 120'),
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dateOfBirthMeta = const VerificationMeta(
    'dateOfBirth',
  );
  @override
  late final GeneratedColumn<DateTime> dateOfBirth = GeneratedColumn<DateTime>(
    'date_of_birth',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _genderMeta = const VerificationMeta('gender');
  @override
  late final GeneratedColumn<String> gender = GeneratedColumn<String>(
    'gender',
    aliasedName,
    false,
    check: () => const CustomExpression(
      "gender IN ('MALE', 'FEMALE', 'NON_BINARY', 'OTHER', 'PREFER_NOT_TO_SAY')",
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _preferredPronounsMeta = const VerificationMeta(
    'preferredPronouns',
  );
  @override
  late final GeneratedColumn<String> preferredPronouns =
      GeneratedColumn<String>(
        'preferred_pronouns',
        aliasedName,
        true,
        additionalChecks: GeneratedColumn.checkTextLength(maxTextLength: 50),
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _idVerifiedMeta = const VerificationMeta(
    'idVerified',
  );
  @override
  late final GeneratedColumn<bool> idVerified = GeneratedColumn<bool>(
    'id_verified',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("id_verified" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _identificationMeta = const VerificationMeta(
    'identification',
  );
  @override
  late final GeneratedColumn<String> identification = GeneratedColumn<String>(
    'identification',
    aliasedName,
    true,
    additionalChecks: GeneratedColumn.checkTextLength(maxTextLength: 500),
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _emailMeta = const VerificationMeta('email');
  @override
  late final GeneratedColumn<String> email = GeneratedColumn<String>(
    'email',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 5,
      maxTextLength: 254,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _phoneMeta = const VerificationMeta('phone');
  @override
  late final GeneratedColumn<String> phone = GeneratedColumn<String>(
    'phone',
    aliasedName,
    true,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 10,
      maxTextLength: 30,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _secretPinMeta = const VerificationMeta(
    'secretPin',
  );
  @override
  late final GeneratedColumn<int> secretPin = GeneratedColumn<int>(
    'secret_pin',
    aliasedName,
    true,
    check: () =>
        const CustomExpression('secret_pin >= 1000 AND secret_pin <= 999999'),
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _decoyPinMeta = const VerificationMeta(
    'decoyPin',
  );
  @override
  late final GeneratedColumn<int> decoyPin = GeneratedColumn<int>(
    'decoy_pin',
    aliasedName,
    true,
    check: () =>
        const CustomExpression('decoy_pin >= 1000 AND decoy_pin <= 999999'),
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _secretCancelPhraseMeta =
      const VerificationMeta('secretCancelPhrase');
  @override
  late final GeneratedColumn<String> secretCancelPhrase =
      GeneratedColumn<String>(
        'secret_cancel_phrase',
        aliasedName,
        true,
        additionalChecks: GeneratedColumn.checkTextLength(
          minTextLength: 3,
          maxTextLength: 100,
        ),
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _aliasMeta = const VerificationMeta('alias');
  @override
  late final GeneratedColumn<String> alias = GeneratedColumn<String>(
    'alias',
    aliasedName,
    true,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 2,
      maxTextLength: 30,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _cityMeta = const VerificationMeta('city');
  @override
  late final GeneratedColumn<String> city = GeneratedColumn<String>(
    'city',
    aliasedName,
    true,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 100,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _stateMeta = const VerificationMeta('state');
  @override
  late final GeneratedColumn<String> state = GeneratedColumn<String>(
    'state',
    aliasedName,
    true,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 2,
      maxTextLength: 50,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _zipMeta = const VerificationMeta('zip');
  @override
  late final GeneratedColumn<String> zip = GeneratedColumn<String>(
    'zip',
    aliasedName,
    true,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 3,
      maxTextLength: 20,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    userId,
    globalUserId,
    userState,
    firstName,
    lastName,
    displayName,
    age,
    dateOfBirth,
    gender,
    preferredPronouns,
    idVerified,
    identification,
    email,
    phone,
    secretPin,
    decoyPin,
    secretCancelPhrase,
    alias,
    city,
    state,
    zip,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'users';
  @override
  VerificationContext validateIntegrity(
    Insertable<User> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('user_id')) {
      context.handle(
        _userIdMeta,
        userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta),
      );
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('global_user_id')) {
      context.handle(
        _globalUserIdMeta,
        globalUserId.isAcceptableOrUnknown(
          data['global_user_id']!,
          _globalUserIdMeta,
        ),
      );
    }
    if (data.containsKey('user_state')) {
      context.handle(
        _userStateMeta,
        userState.isAcceptableOrUnknown(data['user_state']!, _userStateMeta),
      );
    } else if (isInserting) {
      context.missing(_userStateMeta);
    }
    if (data.containsKey('first_name')) {
      context.handle(
        _firstNameMeta,
        firstName.isAcceptableOrUnknown(data['first_name']!, _firstNameMeta),
      );
    } else if (isInserting) {
      context.missing(_firstNameMeta);
    }
    if (data.containsKey('last_name')) {
      context.handle(
        _lastNameMeta,
        lastName.isAcceptableOrUnknown(data['last_name']!, _lastNameMeta),
      );
    } else if (isInserting) {
      context.missing(_lastNameMeta);
    }
    if (data.containsKey('display_name')) {
      context.handle(
        _displayNameMeta,
        displayName.isAcceptableOrUnknown(
          data['display_name']!,
          _displayNameMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_displayNameMeta);
    }
    if (data.containsKey('age')) {
      context.handle(
        _ageMeta,
        age.isAcceptableOrUnknown(data['age']!, _ageMeta),
      );
    } else if (isInserting) {
      context.missing(_ageMeta);
    }
    if (data.containsKey('date_of_birth')) {
      context.handle(
        _dateOfBirthMeta,
        dateOfBirth.isAcceptableOrUnknown(
          data['date_of_birth']!,
          _dateOfBirthMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_dateOfBirthMeta);
    }
    if (data.containsKey('gender')) {
      context.handle(
        _genderMeta,
        gender.isAcceptableOrUnknown(data['gender']!, _genderMeta),
      );
    } else if (isInserting) {
      context.missing(_genderMeta);
    }
    if (data.containsKey('preferred_pronouns')) {
      context.handle(
        _preferredPronounsMeta,
        preferredPronouns.isAcceptableOrUnknown(
          data['preferred_pronouns']!,
          _preferredPronounsMeta,
        ),
      );
    }
    if (data.containsKey('id_verified')) {
      context.handle(
        _idVerifiedMeta,
        idVerified.isAcceptableOrUnknown(data['id_verified']!, _idVerifiedMeta),
      );
    }
    if (data.containsKey('identification')) {
      context.handle(
        _identificationMeta,
        identification.isAcceptableOrUnknown(
          data['identification']!,
          _identificationMeta,
        ),
      );
    }
    if (data.containsKey('email')) {
      context.handle(
        _emailMeta,
        email.isAcceptableOrUnknown(data['email']!, _emailMeta),
      );
    } else if (isInserting) {
      context.missing(_emailMeta);
    }
    if (data.containsKey('phone')) {
      context.handle(
        _phoneMeta,
        phone.isAcceptableOrUnknown(data['phone']!, _phoneMeta),
      );
    }
    if (data.containsKey('secret_pin')) {
      context.handle(
        _secretPinMeta,
        secretPin.isAcceptableOrUnknown(data['secret_pin']!, _secretPinMeta),
      );
    }
    if (data.containsKey('decoy_pin')) {
      context.handle(
        _decoyPinMeta,
        decoyPin.isAcceptableOrUnknown(data['decoy_pin']!, _decoyPinMeta),
      );
    }
    if (data.containsKey('secret_cancel_phrase')) {
      context.handle(
        _secretCancelPhraseMeta,
        secretCancelPhrase.isAcceptableOrUnknown(
          data['secret_cancel_phrase']!,
          _secretCancelPhraseMeta,
        ),
      );
    }
    if (data.containsKey('alias')) {
      context.handle(
        _aliasMeta,
        alias.isAcceptableOrUnknown(data['alias']!, _aliasMeta),
      );
    }
    if (data.containsKey('city')) {
      context.handle(
        _cityMeta,
        city.isAcceptableOrUnknown(data['city']!, _cityMeta),
      );
    }
    if (data.containsKey('state')) {
      context.handle(
        _stateMeta,
        state.isAcceptableOrUnknown(data['state']!, _stateMeta),
      );
    }
    if (data.containsKey('zip')) {
      context.handle(
        _zipMeta,
        zip.isAcceptableOrUnknown(data['zip']!, _zipMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {userId};
  @override
  User map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return User(
      userId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_id'],
      )!,
      globalUserId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}global_user_id'],
      ),
      userState: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_state'],
      )!,
      firstName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}first_name'],
      )!,
      lastName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_name'],
      )!,
      displayName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}display_name'],
      )!,
      age: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}age'],
      )!,
      dateOfBirth: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}date_of_birth'],
      )!,
      gender: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}gender'],
      )!,
      preferredPronouns: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}preferred_pronouns'],
      ),
      idVerified: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}id_verified'],
      )!,
      identification: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}identification'],
      ),
      email: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}email'],
      )!,
      phone: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}phone'],
      ),
      secretPin: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}secret_pin'],
      ),
      decoyPin: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}decoy_pin'],
      ),
      secretCancelPhrase: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}secret_cancel_phrase'],
      ),
      alias: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}alias'],
      ),
      city: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}city'],
      ),
      state: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}state'],
      ),
      zip: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}zip'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $UsersTable createAlias(String alias) {
    return $UsersTable(attachedDatabase, alias);
  }
}

class User extends DataClass implements Insertable<User> {
  final String userId;
  final int? globalUserId;
  final String userState;
  final String firstName;
  final String lastName;
  final String displayName;
  final int age;
  final DateTime dateOfBirth;
  final String gender;
  final String? preferredPronouns;
  final bool idVerified;
  final String? identification;
  final String email;
  final String? phone;
  final int? secretPin;
  final int? decoyPin;
  final String? secretCancelPhrase;
  final String? alias;
  final String? city;
  final String? state;
  final String? zip;
  final DateTime createdAt;
  final DateTime updatedAt;
  const User({
    required this.userId,
    this.globalUserId,
    required this.userState,
    required this.firstName,
    required this.lastName,
    required this.displayName,
    required this.age,
    required this.dateOfBirth,
    required this.gender,
    this.preferredPronouns,
    required this.idVerified,
    this.identification,
    required this.email,
    this.phone,
    this.secretPin,
    this.decoyPin,
    this.secretCancelPhrase,
    this.alias,
    this.city,
    this.state,
    this.zip,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['user_id'] = Variable<String>(userId);
    if (!nullToAbsent || globalUserId != null) {
      map['global_user_id'] = Variable<int>(globalUserId);
    }
    map['user_state'] = Variable<String>(userState);
    map['first_name'] = Variable<String>(firstName);
    map['last_name'] = Variable<String>(lastName);
    map['display_name'] = Variable<String>(displayName);
    map['age'] = Variable<int>(age);
    map['date_of_birth'] = Variable<DateTime>(dateOfBirth);
    map['gender'] = Variable<String>(gender);
    if (!nullToAbsent || preferredPronouns != null) {
      map['preferred_pronouns'] = Variable<String>(preferredPronouns);
    }
    map['id_verified'] = Variable<bool>(idVerified);
    if (!nullToAbsent || identification != null) {
      map['identification'] = Variable<String>(identification);
    }
    map['email'] = Variable<String>(email);
    if (!nullToAbsent || phone != null) {
      map['phone'] = Variable<String>(phone);
    }
    if (!nullToAbsent || secretPin != null) {
      map['secret_pin'] = Variable<int>(secretPin);
    }
    if (!nullToAbsent || decoyPin != null) {
      map['decoy_pin'] = Variable<int>(decoyPin);
    }
    if (!nullToAbsent || secretCancelPhrase != null) {
      map['secret_cancel_phrase'] = Variable<String>(secretCancelPhrase);
    }
    if (!nullToAbsent || alias != null) {
      map['alias'] = Variable<String>(alias);
    }
    if (!nullToAbsent || city != null) {
      map['city'] = Variable<String>(city);
    }
    if (!nullToAbsent || state != null) {
      map['state'] = Variable<String>(state);
    }
    if (!nullToAbsent || zip != null) {
      map['zip'] = Variable<String>(zip);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  UsersCompanion toCompanion(bool nullToAbsent) {
    return UsersCompanion(
      userId: Value(userId),
      globalUserId: globalUserId == null && nullToAbsent
          ? const Value.absent()
          : Value(globalUserId),
      userState: Value(userState),
      firstName: Value(firstName),
      lastName: Value(lastName),
      displayName: Value(displayName),
      age: Value(age),
      dateOfBirth: Value(dateOfBirth),
      gender: Value(gender),
      preferredPronouns: preferredPronouns == null && nullToAbsent
          ? const Value.absent()
          : Value(preferredPronouns),
      idVerified: Value(idVerified),
      identification: identification == null && nullToAbsent
          ? const Value.absent()
          : Value(identification),
      email: Value(email),
      phone: phone == null && nullToAbsent
          ? const Value.absent()
          : Value(phone),
      secretPin: secretPin == null && nullToAbsent
          ? const Value.absent()
          : Value(secretPin),
      decoyPin: decoyPin == null && nullToAbsent
          ? const Value.absent()
          : Value(decoyPin),
      secretCancelPhrase: secretCancelPhrase == null && nullToAbsent
          ? const Value.absent()
          : Value(secretCancelPhrase),
      alias: alias == null && nullToAbsent
          ? const Value.absent()
          : Value(alias),
      city: city == null && nullToAbsent ? const Value.absent() : Value(city),
      state: state == null && nullToAbsent
          ? const Value.absent()
          : Value(state),
      zip: zip == null && nullToAbsent ? const Value.absent() : Value(zip),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory User.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return User(
      userId: serializer.fromJson<String>(json['userId']),
      globalUserId: serializer.fromJson<int?>(json['globalUserId']),
      userState: serializer.fromJson<String>(json['userState']),
      firstName: serializer.fromJson<String>(json['firstName']),
      lastName: serializer.fromJson<String>(json['lastName']),
      displayName: serializer.fromJson<String>(json['displayName']),
      age: serializer.fromJson<int>(json['age']),
      dateOfBirth: serializer.fromJson<DateTime>(json['dateOfBirth']),
      gender: serializer.fromJson<String>(json['gender']),
      preferredPronouns: serializer.fromJson<String?>(
        json['preferredPronouns'],
      ),
      idVerified: serializer.fromJson<bool>(json['idVerified']),
      identification: serializer.fromJson<String?>(json['identification']),
      email: serializer.fromJson<String>(json['email']),
      phone: serializer.fromJson<String?>(json['phone']),
      secretPin: serializer.fromJson<int?>(json['secretPin']),
      decoyPin: serializer.fromJson<int?>(json['decoyPin']),
      secretCancelPhrase: serializer.fromJson<String?>(
        json['secretCancelPhrase'],
      ),
      alias: serializer.fromJson<String?>(json['alias']),
      city: serializer.fromJson<String?>(json['city']),
      state: serializer.fromJson<String?>(json['state']),
      zip: serializer.fromJson<String?>(json['zip']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'userId': serializer.toJson<String>(userId),
      'globalUserId': serializer.toJson<int?>(globalUserId),
      'userState': serializer.toJson<String>(userState),
      'firstName': serializer.toJson<String>(firstName),
      'lastName': serializer.toJson<String>(lastName),
      'displayName': serializer.toJson<String>(displayName),
      'age': serializer.toJson<int>(age),
      'dateOfBirth': serializer.toJson<DateTime>(dateOfBirth),
      'gender': serializer.toJson<String>(gender),
      'preferredPronouns': serializer.toJson<String?>(preferredPronouns),
      'idVerified': serializer.toJson<bool>(idVerified),
      'identification': serializer.toJson<String?>(identification),
      'email': serializer.toJson<String>(email),
      'phone': serializer.toJson<String?>(phone),
      'secretPin': serializer.toJson<int?>(secretPin),
      'decoyPin': serializer.toJson<int?>(decoyPin),
      'secretCancelPhrase': serializer.toJson<String?>(secretCancelPhrase),
      'alias': serializer.toJson<String?>(alias),
      'city': serializer.toJson<String?>(city),
      'state': serializer.toJson<String?>(state),
      'zip': serializer.toJson<String?>(zip),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  User copyWith({
    String? userId,
    Value<int?> globalUserId = const Value.absent(),
    String? userState,
    String? firstName,
    String? lastName,
    String? displayName,
    int? age,
    DateTime? dateOfBirth,
    String? gender,
    Value<String?> preferredPronouns = const Value.absent(),
    bool? idVerified,
    Value<String?> identification = const Value.absent(),
    String? email,
    Value<String?> phone = const Value.absent(),
    Value<int?> secretPin = const Value.absent(),
    Value<int?> decoyPin = const Value.absent(),
    Value<String?> secretCancelPhrase = const Value.absent(),
    Value<String?> alias = const Value.absent(),
    Value<String?> city = const Value.absent(),
    Value<String?> state = const Value.absent(),
    Value<String?> zip = const Value.absent(),
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => User(
    userId: userId ?? this.userId,
    globalUserId: globalUserId.present ? globalUserId.value : this.globalUserId,
    userState: userState ?? this.userState,
    firstName: firstName ?? this.firstName,
    lastName: lastName ?? this.lastName,
    displayName: displayName ?? this.displayName,
    age: age ?? this.age,
    dateOfBirth: dateOfBirth ?? this.dateOfBirth,
    gender: gender ?? this.gender,
    preferredPronouns: preferredPronouns.present
        ? preferredPronouns.value
        : this.preferredPronouns,
    idVerified: idVerified ?? this.idVerified,
    identification: identification.present
        ? identification.value
        : this.identification,
    email: email ?? this.email,
    phone: phone.present ? phone.value : this.phone,
    secretPin: secretPin.present ? secretPin.value : this.secretPin,
    decoyPin: decoyPin.present ? decoyPin.value : this.decoyPin,
    secretCancelPhrase: secretCancelPhrase.present
        ? secretCancelPhrase.value
        : this.secretCancelPhrase,
    alias: alias.present ? alias.value : this.alias,
    city: city.present ? city.value : this.city,
    state: state.present ? state.value : this.state,
    zip: zip.present ? zip.value : this.zip,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  User copyWithCompanion(UsersCompanion data) {
    return User(
      userId: data.userId.present ? data.userId.value : this.userId,
      globalUserId: data.globalUserId.present
          ? data.globalUserId.value
          : this.globalUserId,
      userState: data.userState.present ? data.userState.value : this.userState,
      firstName: data.firstName.present ? data.firstName.value : this.firstName,
      lastName: data.lastName.present ? data.lastName.value : this.lastName,
      displayName: data.displayName.present
          ? data.displayName.value
          : this.displayName,
      age: data.age.present ? data.age.value : this.age,
      dateOfBirth: data.dateOfBirth.present
          ? data.dateOfBirth.value
          : this.dateOfBirth,
      gender: data.gender.present ? data.gender.value : this.gender,
      preferredPronouns: data.preferredPronouns.present
          ? data.preferredPronouns.value
          : this.preferredPronouns,
      idVerified: data.idVerified.present
          ? data.idVerified.value
          : this.idVerified,
      identification: data.identification.present
          ? data.identification.value
          : this.identification,
      email: data.email.present ? data.email.value : this.email,
      phone: data.phone.present ? data.phone.value : this.phone,
      secretPin: data.secretPin.present ? data.secretPin.value : this.secretPin,
      decoyPin: data.decoyPin.present ? data.decoyPin.value : this.decoyPin,
      secretCancelPhrase: data.secretCancelPhrase.present
          ? data.secretCancelPhrase.value
          : this.secretCancelPhrase,
      alias: data.alias.present ? data.alias.value : this.alias,
      city: data.city.present ? data.city.value : this.city,
      state: data.state.present ? data.state.value : this.state,
      zip: data.zip.present ? data.zip.value : this.zip,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('User(')
          ..write('userId: $userId, ')
          ..write('globalUserId: $globalUserId, ')
          ..write('userState: $userState, ')
          ..write('firstName: $firstName, ')
          ..write('lastName: $lastName, ')
          ..write('displayName: $displayName, ')
          ..write('age: $age, ')
          ..write('dateOfBirth: $dateOfBirth, ')
          ..write('gender: $gender, ')
          ..write('preferredPronouns: $preferredPronouns, ')
          ..write('idVerified: $idVerified, ')
          ..write('identification: $identification, ')
          ..write('email: $email, ')
          ..write('phone: $phone, ')
          ..write('secretPin: $secretPin, ')
          ..write('decoyPin: $decoyPin, ')
          ..write('secretCancelPhrase: $secretCancelPhrase, ')
          ..write('alias: $alias, ')
          ..write('city: $city, ')
          ..write('state: $state, ')
          ..write('zip: $zip, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    userId,
    globalUserId,
    userState,
    firstName,
    lastName,
    displayName,
    age,
    dateOfBirth,
    gender,
    preferredPronouns,
    idVerified,
    identification,
    email,
    phone,
    secretPin,
    decoyPin,
    secretCancelPhrase,
    alias,
    city,
    state,
    zip,
    createdAt,
    updatedAt,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is User &&
          other.userId == this.userId &&
          other.globalUserId == this.globalUserId &&
          other.userState == this.userState &&
          other.firstName == this.firstName &&
          other.lastName == this.lastName &&
          other.displayName == this.displayName &&
          other.age == this.age &&
          other.dateOfBirth == this.dateOfBirth &&
          other.gender == this.gender &&
          other.preferredPronouns == this.preferredPronouns &&
          other.idVerified == this.idVerified &&
          other.identification == this.identification &&
          other.email == this.email &&
          other.phone == this.phone &&
          other.secretPin == this.secretPin &&
          other.decoyPin == this.decoyPin &&
          other.secretCancelPhrase == this.secretCancelPhrase &&
          other.alias == this.alias &&
          other.city == this.city &&
          other.state == this.state &&
          other.zip == this.zip &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class UsersCompanion extends UpdateCompanion<User> {
  final Value<String> userId;
  final Value<int?> globalUserId;
  final Value<String> userState;
  final Value<String> firstName;
  final Value<String> lastName;
  final Value<String> displayName;
  final Value<int> age;
  final Value<DateTime> dateOfBirth;
  final Value<String> gender;
  final Value<String?> preferredPronouns;
  final Value<bool> idVerified;
  final Value<String?> identification;
  final Value<String> email;
  final Value<String?> phone;
  final Value<int?> secretPin;
  final Value<int?> decoyPin;
  final Value<String?> secretCancelPhrase;
  final Value<String?> alias;
  final Value<String?> city;
  final Value<String?> state;
  final Value<String?> zip;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const UsersCompanion({
    this.userId = const Value.absent(),
    this.globalUserId = const Value.absent(),
    this.userState = const Value.absent(),
    this.firstName = const Value.absent(),
    this.lastName = const Value.absent(),
    this.displayName = const Value.absent(),
    this.age = const Value.absent(),
    this.dateOfBirth = const Value.absent(),
    this.gender = const Value.absent(),
    this.preferredPronouns = const Value.absent(),
    this.idVerified = const Value.absent(),
    this.identification = const Value.absent(),
    this.email = const Value.absent(),
    this.phone = const Value.absent(),
    this.secretPin = const Value.absent(),
    this.decoyPin = const Value.absent(),
    this.secretCancelPhrase = const Value.absent(),
    this.alias = const Value.absent(),
    this.city = const Value.absent(),
    this.state = const Value.absent(),
    this.zip = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  UsersCompanion.insert({
    required String userId,
    this.globalUserId = const Value.absent(),
    required String userState,
    required String firstName,
    required String lastName,
    required String displayName,
    required int age,
    required DateTime dateOfBirth,
    required String gender,
    this.preferredPronouns = const Value.absent(),
    this.idVerified = const Value.absent(),
    this.identification = const Value.absent(),
    required String email,
    this.phone = const Value.absent(),
    this.secretPin = const Value.absent(),
    this.decoyPin = const Value.absent(),
    this.secretCancelPhrase = const Value.absent(),
    this.alias = const Value.absent(),
    this.city = const Value.absent(),
    this.state = const Value.absent(),
    this.zip = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : userId = Value(userId),
       userState = Value(userState),
       firstName = Value(firstName),
       lastName = Value(lastName),
       displayName = Value(displayName),
       age = Value(age),
       dateOfBirth = Value(dateOfBirth),
       gender = Value(gender),
       email = Value(email);
  static Insertable<User> custom({
    Expression<String>? userId,
    Expression<int>? globalUserId,
    Expression<String>? userState,
    Expression<String>? firstName,
    Expression<String>? lastName,
    Expression<String>? displayName,
    Expression<int>? age,
    Expression<DateTime>? dateOfBirth,
    Expression<String>? gender,
    Expression<String>? preferredPronouns,
    Expression<bool>? idVerified,
    Expression<String>? identification,
    Expression<String>? email,
    Expression<String>? phone,
    Expression<int>? secretPin,
    Expression<int>? decoyPin,
    Expression<String>? secretCancelPhrase,
    Expression<String>? alias,
    Expression<String>? city,
    Expression<String>? state,
    Expression<String>? zip,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (userId != null) 'user_id': userId,
      if (globalUserId != null) 'global_user_id': globalUserId,
      if (userState != null) 'user_state': userState,
      if (firstName != null) 'first_name': firstName,
      if (lastName != null) 'last_name': lastName,
      if (displayName != null) 'display_name': displayName,
      if (age != null) 'age': age,
      if (dateOfBirth != null) 'date_of_birth': dateOfBirth,
      if (gender != null) 'gender': gender,
      if (preferredPronouns != null) 'preferred_pronouns': preferredPronouns,
      if (idVerified != null) 'id_verified': idVerified,
      if (identification != null) 'identification': identification,
      if (email != null) 'email': email,
      if (phone != null) 'phone': phone,
      if (secretPin != null) 'secret_pin': secretPin,
      if (decoyPin != null) 'decoy_pin': decoyPin,
      if (secretCancelPhrase != null)
        'secret_cancel_phrase': secretCancelPhrase,
      if (alias != null) 'alias': alias,
      if (city != null) 'city': city,
      if (state != null) 'state': state,
      if (zip != null) 'zip': zip,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  UsersCompanion copyWith({
    Value<String>? userId,
    Value<int?>? globalUserId,
    Value<String>? userState,
    Value<String>? firstName,
    Value<String>? lastName,
    Value<String>? displayName,
    Value<int>? age,
    Value<DateTime>? dateOfBirth,
    Value<String>? gender,
    Value<String?>? preferredPronouns,
    Value<bool>? idVerified,
    Value<String?>? identification,
    Value<String>? email,
    Value<String?>? phone,
    Value<int?>? secretPin,
    Value<int?>? decoyPin,
    Value<String?>? secretCancelPhrase,
    Value<String?>? alias,
    Value<String?>? city,
    Value<String?>? state,
    Value<String?>? zip,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return UsersCompanion(
      userId: userId ?? this.userId,
      globalUserId: globalUserId ?? this.globalUserId,
      userState: userState ?? this.userState,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      displayName: displayName ?? this.displayName,
      age: age ?? this.age,
      dateOfBirth: dateOfBirth ?? this.dateOfBirth,
      gender: gender ?? this.gender,
      preferredPronouns: preferredPronouns ?? this.preferredPronouns,
      idVerified: idVerified ?? this.idVerified,
      identification: identification ?? this.identification,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      secretPin: secretPin ?? this.secretPin,
      decoyPin: decoyPin ?? this.decoyPin,
      secretCancelPhrase: secretCancelPhrase ?? this.secretCancelPhrase,
      alias: alias ?? this.alias,
      city: city ?? this.city,
      state: state ?? this.state,
      zip: zip ?? this.zip,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (globalUserId.present) {
      map['global_user_id'] = Variable<int>(globalUserId.value);
    }
    if (userState.present) {
      map['user_state'] = Variable<String>(userState.value);
    }
    if (firstName.present) {
      map['first_name'] = Variable<String>(firstName.value);
    }
    if (lastName.present) {
      map['last_name'] = Variable<String>(lastName.value);
    }
    if (displayName.present) {
      map['display_name'] = Variable<String>(displayName.value);
    }
    if (age.present) {
      map['age'] = Variable<int>(age.value);
    }
    if (dateOfBirth.present) {
      map['date_of_birth'] = Variable<DateTime>(dateOfBirth.value);
    }
    if (gender.present) {
      map['gender'] = Variable<String>(gender.value);
    }
    if (preferredPronouns.present) {
      map['preferred_pronouns'] = Variable<String>(preferredPronouns.value);
    }
    if (idVerified.present) {
      map['id_verified'] = Variable<bool>(idVerified.value);
    }
    if (identification.present) {
      map['identification'] = Variable<String>(identification.value);
    }
    if (email.present) {
      map['email'] = Variable<String>(email.value);
    }
    if (phone.present) {
      map['phone'] = Variable<String>(phone.value);
    }
    if (secretPin.present) {
      map['secret_pin'] = Variable<int>(secretPin.value);
    }
    if (decoyPin.present) {
      map['decoy_pin'] = Variable<int>(decoyPin.value);
    }
    if (secretCancelPhrase.present) {
      map['secret_cancel_phrase'] = Variable<String>(secretCancelPhrase.value);
    }
    if (alias.present) {
      map['alias'] = Variable<String>(alias.value);
    }
    if (city.present) {
      map['city'] = Variable<String>(city.value);
    }
    if (state.present) {
      map['state'] = Variable<String>(state.value);
    }
    if (zip.present) {
      map['zip'] = Variable<String>(zip.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('UsersCompanion(')
          ..write('userId: $userId, ')
          ..write('globalUserId: $globalUserId, ')
          ..write('userState: $userState, ')
          ..write('firstName: $firstName, ')
          ..write('lastName: $lastName, ')
          ..write('displayName: $displayName, ')
          ..write('age: $age, ')
          ..write('dateOfBirth: $dateOfBirth, ')
          ..write('gender: $gender, ')
          ..write('preferredPronouns: $preferredPronouns, ')
          ..write('idVerified: $idVerified, ')
          ..write('identification: $identification, ')
          ..write('email: $email, ')
          ..write('phone: $phone, ')
          ..write('secretPin: $secretPin, ')
          ..write('decoyPin: $decoyPin, ')
          ..write('secretCancelPhrase: $secretCancelPhrase, ')
          ..write('alias: $alias, ')
          ..write('city: $city, ')
          ..write('state: $state, ')
          ..write('zip: $zip, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PartnerConnectionsTable extends PartnerConnections
    with TableInfo<$PartnerConnectionsTable, PartnerConnection> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PartnerConnectionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _connectionIdMeta = const VerificationMeta(
    'connectionId',
  );
  @override
  late final GeneratedColumn<String> connectionId = GeneratedColumn<String>(
    'connection_id',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 8,
      maxTextLength: 64,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _connectionStateMeta = const VerificationMeta(
    'connectionState',
  );
  @override
  late final GeneratedColumn<String> connectionState = GeneratedColumn<String>(
    'connection_state',
    aliasedName,
    false,
    check: () => const CustomExpression(
      "connection_state IN ('PENDING', 'ACTIVE', 'PAUSED', 'ENDED', 'BLOCKED')",
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _userAIdMeta = const VerificationMeta(
    'userAId',
  );
  @override
  late final GeneratedColumn<String> userAId = GeneratedColumn<String>(
    'user_a_id',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 8,
      maxTextLength: 64,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _userBIdMeta = const VerificationMeta(
    'userBId',
  );
  @override
  late final GeneratedColumn<String> userBId = GeneratedColumn<String>(
    'user_b_id',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 8,
      maxTextLength: 64,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _firstDateMeta = const VerificationMeta(
    'firstDate',
  );
  @override
  late final GeneratedColumn<DateTime> firstDate = GeneratedColumn<DateTime>(
    'first_date',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _firstKissMeta = const VerificationMeta(
    'firstKiss',
  );
  @override
  late final GeneratedColumn<DateTime> firstKiss = GeneratedColumn<DateTime>(
    'first_kiss',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _linkDateMeta = const VerificationMeta(
    'linkDate',
  );
  @override
  late final GeneratedColumn<DateTime> linkDate = GeneratedColumn<DateTime>(
    'link_date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _endDateMeta = const VerificationMeta(
    'endDate',
  );
  @override
  late final GeneratedColumn<DateTime> endDate = GeneratedColumn<DateTime>(
    'end_date',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isStableMeta = const VerificationMeta(
    'isStable',
  );
  @override
  late final GeneratedColumn<bool> isStable = GeneratedColumn<bool>(
    'is_stable',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_stable" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _connectionQualityAViewMeta =
      const VerificationMeta('connectionQualityAView');
  @override
  late final GeneratedColumn<int> connectionQualityAView = GeneratedColumn<int>(
    'connection_quality_a_view',
    aliasedName,
    true,
    check: () => const CustomExpression(
      'connection_quality_a_view >= 1 AND connection_quality_a_view <= 10',
    ),
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _connectionQualityBViewMeta =
      const VerificationMeta('connectionQualityBView');
  @override
  late final GeneratedColumn<int> connectionQualityBView = GeneratedColumn<int>(
    'connection_quality_b_view',
    aliasedName,
    true,
    check: () => const CustomExpression(
      'connection_quality_b_view >= 1 AND connection_quality_b_view <= 10',
    ),
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _connectionSafetyAViewMeta =
      const VerificationMeta('connectionSafetyAView');
  @override
  late final GeneratedColumn<int> connectionSafetyAView = GeneratedColumn<int>(
    'connection_safety_a_view',
    aliasedName,
    true,
    check: () => const CustomExpression(
      'connection_safety_a_view >= 1 AND connection_safety_a_view <= 10',
    ),
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _connectionSafetyBViewMeta =
      const VerificationMeta('connectionSafetyBView');
  @override
  late final GeneratedColumn<int> connectionSafetyBView = GeneratedColumn<int>(
    'connection_safety_b_view',
    aliasedName,
    true,
    check: () => const CustomExpression(
      'connection_safety_b_view >= 1 AND connection_safety_b_view <= 10',
    ),
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _loveTankAMeta = const VerificationMeta(
    'loveTankA',
  );
  @override
  late final GeneratedColumn<int> loveTankA = GeneratedColumn<int>(
    'love_tank_a',
    aliasedName,
    false,
    check: () =>
        const CustomExpression('love_tank_a >= 0 AND love_tank_a <= 100'),
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _loveTankBMeta = const VerificationMeta(
    'loveTankB',
  );
  @override
  late final GeneratedColumn<int> loveTankB = GeneratedColumn<int>(
    'love_tank_b',
    aliasedName,
    false,
    check: () =>
        const CustomExpression('love_tank_b >= 0 AND love_tank_b <= 100'),
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    connectionId,
    connectionState,
    userAId,
    userBId,
    firstDate,
    firstKiss,
    linkDate,
    endDate,
    isStable,
    connectionQualityAView,
    connectionQualityBView,
    connectionSafetyAView,
    connectionSafetyBView,
    loveTankA,
    loveTankB,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'partner_connections';
  @override
  VerificationContext validateIntegrity(
    Insertable<PartnerConnection> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('connection_id')) {
      context.handle(
        _connectionIdMeta,
        connectionId.isAcceptableOrUnknown(
          data['connection_id']!,
          _connectionIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_connectionIdMeta);
    }
    if (data.containsKey('connection_state')) {
      context.handle(
        _connectionStateMeta,
        connectionState.isAcceptableOrUnknown(
          data['connection_state']!,
          _connectionStateMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_connectionStateMeta);
    }
    if (data.containsKey('user_a_id')) {
      context.handle(
        _userAIdMeta,
        userAId.isAcceptableOrUnknown(data['user_a_id']!, _userAIdMeta),
      );
    } else if (isInserting) {
      context.missing(_userAIdMeta);
    }
    if (data.containsKey('user_b_id')) {
      context.handle(
        _userBIdMeta,
        userBId.isAcceptableOrUnknown(data['user_b_id']!, _userBIdMeta),
      );
    } else if (isInserting) {
      context.missing(_userBIdMeta);
    }
    if (data.containsKey('first_date')) {
      context.handle(
        _firstDateMeta,
        firstDate.isAcceptableOrUnknown(data['first_date']!, _firstDateMeta),
      );
    }
    if (data.containsKey('first_kiss')) {
      context.handle(
        _firstKissMeta,
        firstKiss.isAcceptableOrUnknown(data['first_kiss']!, _firstKissMeta),
      );
    }
    if (data.containsKey('link_date')) {
      context.handle(
        _linkDateMeta,
        linkDate.isAcceptableOrUnknown(data['link_date']!, _linkDateMeta),
      );
    } else if (isInserting) {
      context.missing(_linkDateMeta);
    }
    if (data.containsKey('end_date')) {
      context.handle(
        _endDateMeta,
        endDate.isAcceptableOrUnknown(data['end_date']!, _endDateMeta),
      );
    }
    if (data.containsKey('is_stable')) {
      context.handle(
        _isStableMeta,
        isStable.isAcceptableOrUnknown(data['is_stable']!, _isStableMeta),
      );
    }
    if (data.containsKey('connection_quality_a_view')) {
      context.handle(
        _connectionQualityAViewMeta,
        connectionQualityAView.isAcceptableOrUnknown(
          data['connection_quality_a_view']!,
          _connectionQualityAViewMeta,
        ),
      );
    }
    if (data.containsKey('connection_quality_b_view')) {
      context.handle(
        _connectionQualityBViewMeta,
        connectionQualityBView.isAcceptableOrUnknown(
          data['connection_quality_b_view']!,
          _connectionQualityBViewMeta,
        ),
      );
    }
    if (data.containsKey('connection_safety_a_view')) {
      context.handle(
        _connectionSafetyAViewMeta,
        connectionSafetyAView.isAcceptableOrUnknown(
          data['connection_safety_a_view']!,
          _connectionSafetyAViewMeta,
        ),
      );
    }
    if (data.containsKey('connection_safety_b_view')) {
      context.handle(
        _connectionSafetyBViewMeta,
        connectionSafetyBView.isAcceptableOrUnknown(
          data['connection_safety_b_view']!,
          _connectionSafetyBViewMeta,
        ),
      );
    }
    if (data.containsKey('love_tank_a')) {
      context.handle(
        _loveTankAMeta,
        loveTankA.isAcceptableOrUnknown(data['love_tank_a']!, _loveTankAMeta),
      );
    }
    if (data.containsKey('love_tank_b')) {
      context.handle(
        _loveTankBMeta,
        loveTankB.isAcceptableOrUnknown(data['love_tank_b']!, _loveTankBMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {connectionId};
  @override
  PartnerConnection map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PartnerConnection(
      connectionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}connection_id'],
      )!,
      connectionState: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}connection_state'],
      )!,
      userAId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_a_id'],
      )!,
      userBId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_b_id'],
      )!,
      firstDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}first_date'],
      ),
      firstKiss: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}first_kiss'],
      ),
      linkDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}link_date'],
      )!,
      endDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}end_date'],
      ),
      isStable: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_stable'],
      )!,
      connectionQualityAView: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}connection_quality_a_view'],
      ),
      connectionQualityBView: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}connection_quality_b_view'],
      ),
      connectionSafetyAView: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}connection_safety_a_view'],
      ),
      connectionSafetyBView: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}connection_safety_b_view'],
      ),
      loveTankA: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}love_tank_a'],
      )!,
      loveTankB: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}love_tank_b'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $PartnerConnectionsTable createAlias(String alias) {
    return $PartnerConnectionsTable(attachedDatabase, alias);
  }
}

class PartnerConnection extends DataClass
    implements Insertable<PartnerConnection> {
  final String connectionId;
  final String connectionState;
  final String userAId;
  final String userBId;
  final DateTime? firstDate;
  final DateTime? firstKiss;
  final DateTime linkDate;
  final DateTime? endDate;
  final bool isStable;
  final int? connectionQualityAView;
  final int? connectionQualityBView;
  final int? connectionSafetyAView;
  final int? connectionSafetyBView;
  final int loveTankA;
  final int loveTankB;
  final DateTime createdAt;
  final DateTime updatedAt;
  const PartnerConnection({
    required this.connectionId,
    required this.connectionState,
    required this.userAId,
    required this.userBId,
    this.firstDate,
    this.firstKiss,
    required this.linkDate,
    this.endDate,
    required this.isStable,
    this.connectionQualityAView,
    this.connectionQualityBView,
    this.connectionSafetyAView,
    this.connectionSafetyBView,
    required this.loveTankA,
    required this.loveTankB,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['connection_id'] = Variable<String>(connectionId);
    map['connection_state'] = Variable<String>(connectionState);
    map['user_a_id'] = Variable<String>(userAId);
    map['user_b_id'] = Variable<String>(userBId);
    if (!nullToAbsent || firstDate != null) {
      map['first_date'] = Variable<DateTime>(firstDate);
    }
    if (!nullToAbsent || firstKiss != null) {
      map['first_kiss'] = Variable<DateTime>(firstKiss);
    }
    map['link_date'] = Variable<DateTime>(linkDate);
    if (!nullToAbsent || endDate != null) {
      map['end_date'] = Variable<DateTime>(endDate);
    }
    map['is_stable'] = Variable<bool>(isStable);
    if (!nullToAbsent || connectionQualityAView != null) {
      map['connection_quality_a_view'] = Variable<int>(connectionQualityAView);
    }
    if (!nullToAbsent || connectionQualityBView != null) {
      map['connection_quality_b_view'] = Variable<int>(connectionQualityBView);
    }
    if (!nullToAbsent || connectionSafetyAView != null) {
      map['connection_safety_a_view'] = Variable<int>(connectionSafetyAView);
    }
    if (!nullToAbsent || connectionSafetyBView != null) {
      map['connection_safety_b_view'] = Variable<int>(connectionSafetyBView);
    }
    map['love_tank_a'] = Variable<int>(loveTankA);
    map['love_tank_b'] = Variable<int>(loveTankB);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  PartnerConnectionsCompanion toCompanion(bool nullToAbsent) {
    return PartnerConnectionsCompanion(
      connectionId: Value(connectionId),
      connectionState: Value(connectionState),
      userAId: Value(userAId),
      userBId: Value(userBId),
      firstDate: firstDate == null && nullToAbsent
          ? const Value.absent()
          : Value(firstDate),
      firstKiss: firstKiss == null && nullToAbsent
          ? const Value.absent()
          : Value(firstKiss),
      linkDate: Value(linkDate),
      endDate: endDate == null && nullToAbsent
          ? const Value.absent()
          : Value(endDate),
      isStable: Value(isStable),
      connectionQualityAView: connectionQualityAView == null && nullToAbsent
          ? const Value.absent()
          : Value(connectionQualityAView),
      connectionQualityBView: connectionQualityBView == null && nullToAbsent
          ? const Value.absent()
          : Value(connectionQualityBView),
      connectionSafetyAView: connectionSafetyAView == null && nullToAbsent
          ? const Value.absent()
          : Value(connectionSafetyAView),
      connectionSafetyBView: connectionSafetyBView == null && nullToAbsent
          ? const Value.absent()
          : Value(connectionSafetyBView),
      loveTankA: Value(loveTankA),
      loveTankB: Value(loveTankB),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory PartnerConnection.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PartnerConnection(
      connectionId: serializer.fromJson<String>(json['connectionId']),
      connectionState: serializer.fromJson<String>(json['connectionState']),
      userAId: serializer.fromJson<String>(json['userAId']),
      userBId: serializer.fromJson<String>(json['userBId']),
      firstDate: serializer.fromJson<DateTime?>(json['firstDate']),
      firstKiss: serializer.fromJson<DateTime?>(json['firstKiss']),
      linkDate: serializer.fromJson<DateTime>(json['linkDate']),
      endDate: serializer.fromJson<DateTime?>(json['endDate']),
      isStable: serializer.fromJson<bool>(json['isStable']),
      connectionQualityAView: serializer.fromJson<int?>(
        json['connectionQualityAView'],
      ),
      connectionQualityBView: serializer.fromJson<int?>(
        json['connectionQualityBView'],
      ),
      connectionSafetyAView: serializer.fromJson<int?>(
        json['connectionSafetyAView'],
      ),
      connectionSafetyBView: serializer.fromJson<int?>(
        json['connectionSafetyBView'],
      ),
      loveTankA: serializer.fromJson<int>(json['loveTankA']),
      loveTankB: serializer.fromJson<int>(json['loveTankB']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'connectionId': serializer.toJson<String>(connectionId),
      'connectionState': serializer.toJson<String>(connectionState),
      'userAId': serializer.toJson<String>(userAId),
      'userBId': serializer.toJson<String>(userBId),
      'firstDate': serializer.toJson<DateTime?>(firstDate),
      'firstKiss': serializer.toJson<DateTime?>(firstKiss),
      'linkDate': serializer.toJson<DateTime>(linkDate),
      'endDate': serializer.toJson<DateTime?>(endDate),
      'isStable': serializer.toJson<bool>(isStable),
      'connectionQualityAView': serializer.toJson<int?>(connectionQualityAView),
      'connectionQualityBView': serializer.toJson<int?>(connectionQualityBView),
      'connectionSafetyAView': serializer.toJson<int?>(connectionSafetyAView),
      'connectionSafetyBView': serializer.toJson<int?>(connectionSafetyBView),
      'loveTankA': serializer.toJson<int>(loveTankA),
      'loveTankB': serializer.toJson<int>(loveTankB),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  PartnerConnection copyWith({
    String? connectionId,
    String? connectionState,
    String? userAId,
    String? userBId,
    Value<DateTime?> firstDate = const Value.absent(),
    Value<DateTime?> firstKiss = const Value.absent(),
    DateTime? linkDate,
    Value<DateTime?> endDate = const Value.absent(),
    bool? isStable,
    Value<int?> connectionQualityAView = const Value.absent(),
    Value<int?> connectionQualityBView = const Value.absent(),
    Value<int?> connectionSafetyAView = const Value.absent(),
    Value<int?> connectionSafetyBView = const Value.absent(),
    int? loveTankA,
    int? loveTankB,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => PartnerConnection(
    connectionId: connectionId ?? this.connectionId,
    connectionState: connectionState ?? this.connectionState,
    userAId: userAId ?? this.userAId,
    userBId: userBId ?? this.userBId,
    firstDate: firstDate.present ? firstDate.value : this.firstDate,
    firstKiss: firstKiss.present ? firstKiss.value : this.firstKiss,
    linkDate: linkDate ?? this.linkDate,
    endDate: endDate.present ? endDate.value : this.endDate,
    isStable: isStable ?? this.isStable,
    connectionQualityAView: connectionQualityAView.present
        ? connectionQualityAView.value
        : this.connectionQualityAView,
    connectionQualityBView: connectionQualityBView.present
        ? connectionQualityBView.value
        : this.connectionQualityBView,
    connectionSafetyAView: connectionSafetyAView.present
        ? connectionSafetyAView.value
        : this.connectionSafetyAView,
    connectionSafetyBView: connectionSafetyBView.present
        ? connectionSafetyBView.value
        : this.connectionSafetyBView,
    loveTankA: loveTankA ?? this.loveTankA,
    loveTankB: loveTankB ?? this.loveTankB,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  PartnerConnection copyWithCompanion(PartnerConnectionsCompanion data) {
    return PartnerConnection(
      connectionId: data.connectionId.present
          ? data.connectionId.value
          : this.connectionId,
      connectionState: data.connectionState.present
          ? data.connectionState.value
          : this.connectionState,
      userAId: data.userAId.present ? data.userAId.value : this.userAId,
      userBId: data.userBId.present ? data.userBId.value : this.userBId,
      firstDate: data.firstDate.present ? data.firstDate.value : this.firstDate,
      firstKiss: data.firstKiss.present ? data.firstKiss.value : this.firstKiss,
      linkDate: data.linkDate.present ? data.linkDate.value : this.linkDate,
      endDate: data.endDate.present ? data.endDate.value : this.endDate,
      isStable: data.isStable.present ? data.isStable.value : this.isStable,
      connectionQualityAView: data.connectionQualityAView.present
          ? data.connectionQualityAView.value
          : this.connectionQualityAView,
      connectionQualityBView: data.connectionQualityBView.present
          ? data.connectionQualityBView.value
          : this.connectionQualityBView,
      connectionSafetyAView: data.connectionSafetyAView.present
          ? data.connectionSafetyAView.value
          : this.connectionSafetyAView,
      connectionSafetyBView: data.connectionSafetyBView.present
          ? data.connectionSafetyBView.value
          : this.connectionSafetyBView,
      loveTankA: data.loveTankA.present ? data.loveTankA.value : this.loveTankA,
      loveTankB: data.loveTankB.present ? data.loveTankB.value : this.loveTankB,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PartnerConnection(')
          ..write('connectionId: $connectionId, ')
          ..write('connectionState: $connectionState, ')
          ..write('userAId: $userAId, ')
          ..write('userBId: $userBId, ')
          ..write('firstDate: $firstDate, ')
          ..write('firstKiss: $firstKiss, ')
          ..write('linkDate: $linkDate, ')
          ..write('endDate: $endDate, ')
          ..write('isStable: $isStable, ')
          ..write('connectionQualityAView: $connectionQualityAView, ')
          ..write('connectionQualityBView: $connectionQualityBView, ')
          ..write('connectionSafetyAView: $connectionSafetyAView, ')
          ..write('connectionSafetyBView: $connectionSafetyBView, ')
          ..write('loveTankA: $loveTankA, ')
          ..write('loveTankB: $loveTankB, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    connectionId,
    connectionState,
    userAId,
    userBId,
    firstDate,
    firstKiss,
    linkDate,
    endDate,
    isStable,
    connectionQualityAView,
    connectionQualityBView,
    connectionSafetyAView,
    connectionSafetyBView,
    loveTankA,
    loveTankB,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PartnerConnection &&
          other.connectionId == this.connectionId &&
          other.connectionState == this.connectionState &&
          other.userAId == this.userAId &&
          other.userBId == this.userBId &&
          other.firstDate == this.firstDate &&
          other.firstKiss == this.firstKiss &&
          other.linkDate == this.linkDate &&
          other.endDate == this.endDate &&
          other.isStable == this.isStable &&
          other.connectionQualityAView == this.connectionQualityAView &&
          other.connectionQualityBView == this.connectionQualityBView &&
          other.connectionSafetyAView == this.connectionSafetyAView &&
          other.connectionSafetyBView == this.connectionSafetyBView &&
          other.loveTankA == this.loveTankA &&
          other.loveTankB == this.loveTankB &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class PartnerConnectionsCompanion extends UpdateCompanion<PartnerConnection> {
  final Value<String> connectionId;
  final Value<String> connectionState;
  final Value<String> userAId;
  final Value<String> userBId;
  final Value<DateTime?> firstDate;
  final Value<DateTime?> firstKiss;
  final Value<DateTime> linkDate;
  final Value<DateTime?> endDate;
  final Value<bool> isStable;
  final Value<int?> connectionQualityAView;
  final Value<int?> connectionQualityBView;
  final Value<int?> connectionSafetyAView;
  final Value<int?> connectionSafetyBView;
  final Value<int> loveTankA;
  final Value<int> loveTankB;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const PartnerConnectionsCompanion({
    this.connectionId = const Value.absent(),
    this.connectionState = const Value.absent(),
    this.userAId = const Value.absent(),
    this.userBId = const Value.absent(),
    this.firstDate = const Value.absent(),
    this.firstKiss = const Value.absent(),
    this.linkDate = const Value.absent(),
    this.endDate = const Value.absent(),
    this.isStable = const Value.absent(),
    this.connectionQualityAView = const Value.absent(),
    this.connectionQualityBView = const Value.absent(),
    this.connectionSafetyAView = const Value.absent(),
    this.connectionSafetyBView = const Value.absent(),
    this.loveTankA = const Value.absent(),
    this.loveTankB = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PartnerConnectionsCompanion.insert({
    required String connectionId,
    required String connectionState,
    required String userAId,
    required String userBId,
    this.firstDate = const Value.absent(),
    this.firstKiss = const Value.absent(),
    required DateTime linkDate,
    this.endDate = const Value.absent(),
    this.isStable = const Value.absent(),
    this.connectionQualityAView = const Value.absent(),
    this.connectionQualityBView = const Value.absent(),
    this.connectionSafetyAView = const Value.absent(),
    this.connectionSafetyBView = const Value.absent(),
    this.loveTankA = const Value.absent(),
    this.loveTankB = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : connectionId = Value(connectionId),
       connectionState = Value(connectionState),
       userAId = Value(userAId),
       userBId = Value(userBId),
       linkDate = Value(linkDate);
  static Insertable<PartnerConnection> custom({
    Expression<String>? connectionId,
    Expression<String>? connectionState,
    Expression<String>? userAId,
    Expression<String>? userBId,
    Expression<DateTime>? firstDate,
    Expression<DateTime>? firstKiss,
    Expression<DateTime>? linkDate,
    Expression<DateTime>? endDate,
    Expression<bool>? isStable,
    Expression<int>? connectionQualityAView,
    Expression<int>? connectionQualityBView,
    Expression<int>? connectionSafetyAView,
    Expression<int>? connectionSafetyBView,
    Expression<int>? loveTankA,
    Expression<int>? loveTankB,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (connectionId != null) 'connection_id': connectionId,
      if (connectionState != null) 'connection_state': connectionState,
      if (userAId != null) 'user_a_id': userAId,
      if (userBId != null) 'user_b_id': userBId,
      if (firstDate != null) 'first_date': firstDate,
      if (firstKiss != null) 'first_kiss': firstKiss,
      if (linkDate != null) 'link_date': linkDate,
      if (endDate != null) 'end_date': endDate,
      if (isStable != null) 'is_stable': isStable,
      if (connectionQualityAView != null)
        'connection_quality_a_view': connectionQualityAView,
      if (connectionQualityBView != null)
        'connection_quality_b_view': connectionQualityBView,
      if (connectionSafetyAView != null)
        'connection_safety_a_view': connectionSafetyAView,
      if (connectionSafetyBView != null)
        'connection_safety_b_view': connectionSafetyBView,
      if (loveTankA != null) 'love_tank_a': loveTankA,
      if (loveTankB != null) 'love_tank_b': loveTankB,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PartnerConnectionsCompanion copyWith({
    Value<String>? connectionId,
    Value<String>? connectionState,
    Value<String>? userAId,
    Value<String>? userBId,
    Value<DateTime?>? firstDate,
    Value<DateTime?>? firstKiss,
    Value<DateTime>? linkDate,
    Value<DateTime?>? endDate,
    Value<bool>? isStable,
    Value<int?>? connectionQualityAView,
    Value<int?>? connectionQualityBView,
    Value<int?>? connectionSafetyAView,
    Value<int?>? connectionSafetyBView,
    Value<int>? loveTankA,
    Value<int>? loveTankB,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return PartnerConnectionsCompanion(
      connectionId: connectionId ?? this.connectionId,
      connectionState: connectionState ?? this.connectionState,
      userAId: userAId ?? this.userAId,
      userBId: userBId ?? this.userBId,
      firstDate: firstDate ?? this.firstDate,
      firstKiss: firstKiss ?? this.firstKiss,
      linkDate: linkDate ?? this.linkDate,
      endDate: endDate ?? this.endDate,
      isStable: isStable ?? this.isStable,
      connectionQualityAView:
          connectionQualityAView ?? this.connectionQualityAView,
      connectionQualityBView:
          connectionQualityBView ?? this.connectionQualityBView,
      connectionSafetyAView:
          connectionSafetyAView ?? this.connectionSafetyAView,
      connectionSafetyBView:
          connectionSafetyBView ?? this.connectionSafetyBView,
      loveTankA: loveTankA ?? this.loveTankA,
      loveTankB: loveTankB ?? this.loveTankB,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (connectionId.present) {
      map['connection_id'] = Variable<String>(connectionId.value);
    }
    if (connectionState.present) {
      map['connection_state'] = Variable<String>(connectionState.value);
    }
    if (userAId.present) {
      map['user_a_id'] = Variable<String>(userAId.value);
    }
    if (userBId.present) {
      map['user_b_id'] = Variable<String>(userBId.value);
    }
    if (firstDate.present) {
      map['first_date'] = Variable<DateTime>(firstDate.value);
    }
    if (firstKiss.present) {
      map['first_kiss'] = Variable<DateTime>(firstKiss.value);
    }
    if (linkDate.present) {
      map['link_date'] = Variable<DateTime>(linkDate.value);
    }
    if (endDate.present) {
      map['end_date'] = Variable<DateTime>(endDate.value);
    }
    if (isStable.present) {
      map['is_stable'] = Variable<bool>(isStable.value);
    }
    if (connectionQualityAView.present) {
      map['connection_quality_a_view'] = Variable<int>(
        connectionQualityAView.value,
      );
    }
    if (connectionQualityBView.present) {
      map['connection_quality_b_view'] = Variable<int>(
        connectionQualityBView.value,
      );
    }
    if (connectionSafetyAView.present) {
      map['connection_safety_a_view'] = Variable<int>(
        connectionSafetyAView.value,
      );
    }
    if (connectionSafetyBView.present) {
      map['connection_safety_b_view'] = Variable<int>(
        connectionSafetyBView.value,
      );
    }
    if (loveTankA.present) {
      map['love_tank_a'] = Variable<int>(loveTankA.value);
    }
    if (loveTankB.present) {
      map['love_tank_b'] = Variable<int>(loveTankB.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PartnerConnectionsCompanion(')
          ..write('connectionId: $connectionId, ')
          ..write('connectionState: $connectionState, ')
          ..write('userAId: $userAId, ')
          ..write('userBId: $userBId, ')
          ..write('firstDate: $firstDate, ')
          ..write('firstKiss: $firstKiss, ')
          ..write('linkDate: $linkDate, ')
          ..write('endDate: $endDate, ')
          ..write('isStable: $isStable, ')
          ..write('connectionQualityAView: $connectionQualityAView, ')
          ..write('connectionQualityBView: $connectionQualityBView, ')
          ..write('connectionSafetyAView: $connectionSafetyAView, ')
          ..write('connectionSafetyBView: $connectionSafetyBView, ')
          ..write('loveTankA: $loveTankA, ')
          ..write('loveTankB: $loveTankB, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $GeoLocationsTable extends GeoLocations
    with TableInfo<$GeoLocationsTable, GeoLocation> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $GeoLocationsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _locationIdMeta = const VerificationMeta(
    'locationId',
  );
  @override
  late final GeneratedColumn<int> locationId = GeneratedColumn<int>(
    'location_id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _latitudeMeta = const VerificationMeta(
    'latitude',
  );
  @override
  late final GeneratedColumn<double> latitude = GeneratedColumn<double>(
    'latitude',
    aliasedName,
    false,
    check: () => const CustomExpression('latitude >= -90 AND latitude <= 90'),
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _longitudeMeta = const VerificationMeta(
    'longitude',
  );
  @override
  late final GeneratedColumn<double> longitude = GeneratedColumn<double>(
    'longitude',
    aliasedName,
    false,
    check: () =>
        const CustomExpression('longitude >= -180 AND longitude <= 180'),
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _accuracyMetersMeta = const VerificationMeta(
    'accuracyMeters',
  );
  @override
  late final GeneratedColumn<double> accuracyMeters = GeneratedColumn<double>(
    'accuracy_meters',
    aliasedName,
    true,
    check: () => const CustomExpression('accuracy_meters >= 0'),
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _associatedUserIdMeta = const VerificationMeta(
    'associatedUserId',
  );
  @override
  late final GeneratedColumn<String> associatedUserId = GeneratedColumn<String>(
    'associated_user_id',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 8,
      maxTextLength: 64,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isBedroomMeta = const VerificationMeta(
    'isBedroom',
  );
  @override
  late final GeneratedColumn<bool> isBedroom = GeneratedColumn<bool>(
    'is_bedroom',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_bedroom" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    true,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 100,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _streetNumberMeta = const VerificationMeta(
    'streetNumber',
  );
  @override
  late final GeneratedColumn<String> streetNumber = GeneratedColumn<String>(
    'street_number',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _streetNameMeta = const VerificationMeta(
    'streetName',
  );
  @override
  late final GeneratedColumn<String> streetName = GeneratedColumn<String>(
    'street_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _cityMeta = const VerificationMeta('city');
  @override
  late final GeneratedColumn<String> city = GeneratedColumn<String>(
    'city',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _stateMeta = const VerificationMeta('state');
  @override
  late final GeneratedColumn<String> state = GeneratedColumn<String>(
    'state',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _postalCodeMeta = const VerificationMeta(
    'postalCode',
  );
  @override
  late final GeneratedColumn<String> postalCode = GeneratedColumn<String>(
    'postal_code',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _countryMeta = const VerificationMeta(
    'country',
  );
  @override
  late final GeneratedColumn<String> country = GeneratedColumn<String>(
    'country',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _formattedAddressMeta = const VerificationMeta(
    'formattedAddress',
  );
  @override
  late final GeneratedColumn<String> formattedAddress = GeneratedColumn<String>(
    'formatted_address',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _placeIdMeta = const VerificationMeta(
    'placeId',
  );
  @override
  late final GeneratedColumn<String> placeId = GeneratedColumn<String>(
    'place_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _floorLevelMeta = const VerificationMeta(
    'floorLevel',
  );
  @override
  late final GeneratedColumn<String> floorLevel = GeneratedColumn<String>(
    'floor_level',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _roomDetailsMeta = const VerificationMeta(
    'roomDetails',
  );
  @override
  late final GeneratedColumn<String> roomDetails = GeneratedColumn<String>(
    'room_details',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _accessCodeMeta = const VerificationMeta(
    'accessCode',
  );
  @override
  late final GeneratedColumn<String> accessCode = GeneratedColumn<String>(
    'access_code',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _locationNotesMeta = const VerificationMeta(
    'locationNotes',
  );
  @override
  late final GeneratedColumn<String> locationNotes = GeneratedColumn<String>(
    'location_notes',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    locationId,
    latitude,
    longitude,
    accuracyMeters,
    associatedUserId,
    isBedroom,
    name,
    streetNumber,
    streetName,
    city,
    state,
    postalCode,
    country,
    formattedAddress,
    placeId,
    floorLevel,
    roomDetails,
    accessCode,
    locationNotes,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'geo_locations';
  @override
  VerificationContext validateIntegrity(
    Insertable<GeoLocation> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('location_id')) {
      context.handle(
        _locationIdMeta,
        locationId.isAcceptableOrUnknown(data['location_id']!, _locationIdMeta),
      );
    }
    if (data.containsKey('latitude')) {
      context.handle(
        _latitudeMeta,
        latitude.isAcceptableOrUnknown(data['latitude']!, _latitudeMeta),
      );
    } else if (isInserting) {
      context.missing(_latitudeMeta);
    }
    if (data.containsKey('longitude')) {
      context.handle(
        _longitudeMeta,
        longitude.isAcceptableOrUnknown(data['longitude']!, _longitudeMeta),
      );
    } else if (isInserting) {
      context.missing(_longitudeMeta);
    }
    if (data.containsKey('accuracy_meters')) {
      context.handle(
        _accuracyMetersMeta,
        accuracyMeters.isAcceptableOrUnknown(
          data['accuracy_meters']!,
          _accuracyMetersMeta,
        ),
      );
    }
    if (data.containsKey('associated_user_id')) {
      context.handle(
        _associatedUserIdMeta,
        associatedUserId.isAcceptableOrUnknown(
          data['associated_user_id']!,
          _associatedUserIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_associatedUserIdMeta);
    }
    if (data.containsKey('is_bedroom')) {
      context.handle(
        _isBedroomMeta,
        isBedroom.isAcceptableOrUnknown(data['is_bedroom']!, _isBedroomMeta),
      );
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    }
    if (data.containsKey('street_number')) {
      context.handle(
        _streetNumberMeta,
        streetNumber.isAcceptableOrUnknown(
          data['street_number']!,
          _streetNumberMeta,
        ),
      );
    }
    if (data.containsKey('street_name')) {
      context.handle(
        _streetNameMeta,
        streetName.isAcceptableOrUnknown(data['street_name']!, _streetNameMeta),
      );
    }
    if (data.containsKey('city')) {
      context.handle(
        _cityMeta,
        city.isAcceptableOrUnknown(data['city']!, _cityMeta),
      );
    }
    if (data.containsKey('state')) {
      context.handle(
        _stateMeta,
        state.isAcceptableOrUnknown(data['state']!, _stateMeta),
      );
    }
    if (data.containsKey('postal_code')) {
      context.handle(
        _postalCodeMeta,
        postalCode.isAcceptableOrUnknown(data['postal_code']!, _postalCodeMeta),
      );
    }
    if (data.containsKey('country')) {
      context.handle(
        _countryMeta,
        country.isAcceptableOrUnknown(data['country']!, _countryMeta),
      );
    }
    if (data.containsKey('formatted_address')) {
      context.handle(
        _formattedAddressMeta,
        formattedAddress.isAcceptableOrUnknown(
          data['formatted_address']!,
          _formattedAddressMeta,
        ),
      );
    }
    if (data.containsKey('place_id')) {
      context.handle(
        _placeIdMeta,
        placeId.isAcceptableOrUnknown(data['place_id']!, _placeIdMeta),
      );
    }
    if (data.containsKey('floor_level')) {
      context.handle(
        _floorLevelMeta,
        floorLevel.isAcceptableOrUnknown(data['floor_level']!, _floorLevelMeta),
      );
    }
    if (data.containsKey('room_details')) {
      context.handle(
        _roomDetailsMeta,
        roomDetails.isAcceptableOrUnknown(
          data['room_details']!,
          _roomDetailsMeta,
        ),
      );
    }
    if (data.containsKey('access_code')) {
      context.handle(
        _accessCodeMeta,
        accessCode.isAcceptableOrUnknown(data['access_code']!, _accessCodeMeta),
      );
    }
    if (data.containsKey('location_notes')) {
      context.handle(
        _locationNotesMeta,
        locationNotes.isAcceptableOrUnknown(
          data['location_notes']!,
          _locationNotesMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {locationId};
  @override
  GeoLocation map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return GeoLocation(
      locationId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}location_id'],
      )!,
      latitude: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}latitude'],
      )!,
      longitude: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}longitude'],
      )!,
      accuracyMeters: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}accuracy_meters'],
      ),
      associatedUserId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}associated_user_id'],
      )!,
      isBedroom: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_bedroom'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      ),
      streetNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}street_number'],
      ),
      streetName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}street_name'],
      ),
      city: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}city'],
      ),
      state: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}state'],
      ),
      postalCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}postal_code'],
      ),
      country: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}country'],
      ),
      formattedAddress: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}formatted_address'],
      ),
      placeId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}place_id'],
      ),
      floorLevel: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}floor_level'],
      ),
      roomDetails: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}room_details'],
      ),
      accessCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}access_code'],
      ),
      locationNotes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}location_notes'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $GeoLocationsTable createAlias(String alias) {
    return $GeoLocationsTable(attachedDatabase, alias);
  }
}

class GeoLocation extends DataClass implements Insertable<GeoLocation> {
  final int locationId;
  final double latitude;
  final double longitude;
  final double? accuracyMeters;
  final String associatedUserId;
  final bool isBedroom;
  final String? name;
  final String? streetNumber;
  final String? streetName;
  final String? city;
  final String? state;
  final String? postalCode;
  final String? country;
  final String? formattedAddress;
  final String? placeId;
  final String? floorLevel;
  final String? roomDetails;
  final String? accessCode;
  final String? locationNotes;
  final DateTime createdAt;
  const GeoLocation({
    required this.locationId,
    required this.latitude,
    required this.longitude,
    this.accuracyMeters,
    required this.associatedUserId,
    required this.isBedroom,
    this.name,
    this.streetNumber,
    this.streetName,
    this.city,
    this.state,
    this.postalCode,
    this.country,
    this.formattedAddress,
    this.placeId,
    this.floorLevel,
    this.roomDetails,
    this.accessCode,
    this.locationNotes,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['location_id'] = Variable<int>(locationId);
    map['latitude'] = Variable<double>(latitude);
    map['longitude'] = Variable<double>(longitude);
    if (!nullToAbsent || accuracyMeters != null) {
      map['accuracy_meters'] = Variable<double>(accuracyMeters);
    }
    map['associated_user_id'] = Variable<String>(associatedUserId);
    map['is_bedroom'] = Variable<bool>(isBedroom);
    if (!nullToAbsent || name != null) {
      map['name'] = Variable<String>(name);
    }
    if (!nullToAbsent || streetNumber != null) {
      map['street_number'] = Variable<String>(streetNumber);
    }
    if (!nullToAbsent || streetName != null) {
      map['street_name'] = Variable<String>(streetName);
    }
    if (!nullToAbsent || city != null) {
      map['city'] = Variable<String>(city);
    }
    if (!nullToAbsent || state != null) {
      map['state'] = Variable<String>(state);
    }
    if (!nullToAbsent || postalCode != null) {
      map['postal_code'] = Variable<String>(postalCode);
    }
    if (!nullToAbsent || country != null) {
      map['country'] = Variable<String>(country);
    }
    if (!nullToAbsent || formattedAddress != null) {
      map['formatted_address'] = Variable<String>(formattedAddress);
    }
    if (!nullToAbsent || placeId != null) {
      map['place_id'] = Variable<String>(placeId);
    }
    if (!nullToAbsent || floorLevel != null) {
      map['floor_level'] = Variable<String>(floorLevel);
    }
    if (!nullToAbsent || roomDetails != null) {
      map['room_details'] = Variable<String>(roomDetails);
    }
    if (!nullToAbsent || accessCode != null) {
      map['access_code'] = Variable<String>(accessCode);
    }
    if (!nullToAbsent || locationNotes != null) {
      map['location_notes'] = Variable<String>(locationNotes);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  GeoLocationsCompanion toCompanion(bool nullToAbsent) {
    return GeoLocationsCompanion(
      locationId: Value(locationId),
      latitude: Value(latitude),
      longitude: Value(longitude),
      accuracyMeters: accuracyMeters == null && nullToAbsent
          ? const Value.absent()
          : Value(accuracyMeters),
      associatedUserId: Value(associatedUserId),
      isBedroom: Value(isBedroom),
      name: name == null && nullToAbsent ? const Value.absent() : Value(name),
      streetNumber: streetNumber == null && nullToAbsent
          ? const Value.absent()
          : Value(streetNumber),
      streetName: streetName == null && nullToAbsent
          ? const Value.absent()
          : Value(streetName),
      city: city == null && nullToAbsent ? const Value.absent() : Value(city),
      state: state == null && nullToAbsent
          ? const Value.absent()
          : Value(state),
      postalCode: postalCode == null && nullToAbsent
          ? const Value.absent()
          : Value(postalCode),
      country: country == null && nullToAbsent
          ? const Value.absent()
          : Value(country),
      formattedAddress: formattedAddress == null && nullToAbsent
          ? const Value.absent()
          : Value(formattedAddress),
      placeId: placeId == null && nullToAbsent
          ? const Value.absent()
          : Value(placeId),
      floorLevel: floorLevel == null && nullToAbsent
          ? const Value.absent()
          : Value(floorLevel),
      roomDetails: roomDetails == null && nullToAbsent
          ? const Value.absent()
          : Value(roomDetails),
      accessCode: accessCode == null && nullToAbsent
          ? const Value.absent()
          : Value(accessCode),
      locationNotes: locationNotes == null && nullToAbsent
          ? const Value.absent()
          : Value(locationNotes),
      createdAt: Value(createdAt),
    );
  }

  factory GeoLocation.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return GeoLocation(
      locationId: serializer.fromJson<int>(json['locationId']),
      latitude: serializer.fromJson<double>(json['latitude']),
      longitude: serializer.fromJson<double>(json['longitude']),
      accuracyMeters: serializer.fromJson<double?>(json['accuracyMeters']),
      associatedUserId: serializer.fromJson<String>(json['associatedUserId']),
      isBedroom: serializer.fromJson<bool>(json['isBedroom']),
      name: serializer.fromJson<String?>(json['name']),
      streetNumber: serializer.fromJson<String?>(json['streetNumber']),
      streetName: serializer.fromJson<String?>(json['streetName']),
      city: serializer.fromJson<String?>(json['city']),
      state: serializer.fromJson<String?>(json['state']),
      postalCode: serializer.fromJson<String?>(json['postalCode']),
      country: serializer.fromJson<String?>(json['country']),
      formattedAddress: serializer.fromJson<String?>(json['formattedAddress']),
      placeId: serializer.fromJson<String?>(json['placeId']),
      floorLevel: serializer.fromJson<String?>(json['floorLevel']),
      roomDetails: serializer.fromJson<String?>(json['roomDetails']),
      accessCode: serializer.fromJson<String?>(json['accessCode']),
      locationNotes: serializer.fromJson<String?>(json['locationNotes']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'locationId': serializer.toJson<int>(locationId),
      'latitude': serializer.toJson<double>(latitude),
      'longitude': serializer.toJson<double>(longitude),
      'accuracyMeters': serializer.toJson<double?>(accuracyMeters),
      'associatedUserId': serializer.toJson<String>(associatedUserId),
      'isBedroom': serializer.toJson<bool>(isBedroom),
      'name': serializer.toJson<String?>(name),
      'streetNumber': serializer.toJson<String?>(streetNumber),
      'streetName': serializer.toJson<String?>(streetName),
      'city': serializer.toJson<String?>(city),
      'state': serializer.toJson<String?>(state),
      'postalCode': serializer.toJson<String?>(postalCode),
      'country': serializer.toJson<String?>(country),
      'formattedAddress': serializer.toJson<String?>(formattedAddress),
      'placeId': serializer.toJson<String?>(placeId),
      'floorLevel': serializer.toJson<String?>(floorLevel),
      'roomDetails': serializer.toJson<String?>(roomDetails),
      'accessCode': serializer.toJson<String?>(accessCode),
      'locationNotes': serializer.toJson<String?>(locationNotes),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  GeoLocation copyWith({
    int? locationId,
    double? latitude,
    double? longitude,
    Value<double?> accuracyMeters = const Value.absent(),
    String? associatedUserId,
    bool? isBedroom,
    Value<String?> name = const Value.absent(),
    Value<String?> streetNumber = const Value.absent(),
    Value<String?> streetName = const Value.absent(),
    Value<String?> city = const Value.absent(),
    Value<String?> state = const Value.absent(),
    Value<String?> postalCode = const Value.absent(),
    Value<String?> country = const Value.absent(),
    Value<String?> formattedAddress = const Value.absent(),
    Value<String?> placeId = const Value.absent(),
    Value<String?> floorLevel = const Value.absent(),
    Value<String?> roomDetails = const Value.absent(),
    Value<String?> accessCode = const Value.absent(),
    Value<String?> locationNotes = const Value.absent(),
    DateTime? createdAt,
  }) => GeoLocation(
    locationId: locationId ?? this.locationId,
    latitude: latitude ?? this.latitude,
    longitude: longitude ?? this.longitude,
    accuracyMeters: accuracyMeters.present
        ? accuracyMeters.value
        : this.accuracyMeters,
    associatedUserId: associatedUserId ?? this.associatedUserId,
    isBedroom: isBedroom ?? this.isBedroom,
    name: name.present ? name.value : this.name,
    streetNumber: streetNumber.present ? streetNumber.value : this.streetNumber,
    streetName: streetName.present ? streetName.value : this.streetName,
    city: city.present ? city.value : this.city,
    state: state.present ? state.value : this.state,
    postalCode: postalCode.present ? postalCode.value : this.postalCode,
    country: country.present ? country.value : this.country,
    formattedAddress: formattedAddress.present
        ? formattedAddress.value
        : this.formattedAddress,
    placeId: placeId.present ? placeId.value : this.placeId,
    floorLevel: floorLevel.present ? floorLevel.value : this.floorLevel,
    roomDetails: roomDetails.present ? roomDetails.value : this.roomDetails,
    accessCode: accessCode.present ? accessCode.value : this.accessCode,
    locationNotes: locationNotes.present
        ? locationNotes.value
        : this.locationNotes,
    createdAt: createdAt ?? this.createdAt,
  );
  GeoLocation copyWithCompanion(GeoLocationsCompanion data) {
    return GeoLocation(
      locationId: data.locationId.present
          ? data.locationId.value
          : this.locationId,
      latitude: data.latitude.present ? data.latitude.value : this.latitude,
      longitude: data.longitude.present ? data.longitude.value : this.longitude,
      accuracyMeters: data.accuracyMeters.present
          ? data.accuracyMeters.value
          : this.accuracyMeters,
      associatedUserId: data.associatedUserId.present
          ? data.associatedUserId.value
          : this.associatedUserId,
      isBedroom: data.isBedroom.present ? data.isBedroom.value : this.isBedroom,
      name: data.name.present ? data.name.value : this.name,
      streetNumber: data.streetNumber.present
          ? data.streetNumber.value
          : this.streetNumber,
      streetName: data.streetName.present
          ? data.streetName.value
          : this.streetName,
      city: data.city.present ? data.city.value : this.city,
      state: data.state.present ? data.state.value : this.state,
      postalCode: data.postalCode.present
          ? data.postalCode.value
          : this.postalCode,
      country: data.country.present ? data.country.value : this.country,
      formattedAddress: data.formattedAddress.present
          ? data.formattedAddress.value
          : this.formattedAddress,
      placeId: data.placeId.present ? data.placeId.value : this.placeId,
      floorLevel: data.floorLevel.present
          ? data.floorLevel.value
          : this.floorLevel,
      roomDetails: data.roomDetails.present
          ? data.roomDetails.value
          : this.roomDetails,
      accessCode: data.accessCode.present
          ? data.accessCode.value
          : this.accessCode,
      locationNotes: data.locationNotes.present
          ? data.locationNotes.value
          : this.locationNotes,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('GeoLocation(')
          ..write('locationId: $locationId, ')
          ..write('latitude: $latitude, ')
          ..write('longitude: $longitude, ')
          ..write('accuracyMeters: $accuracyMeters, ')
          ..write('associatedUserId: $associatedUserId, ')
          ..write('isBedroom: $isBedroom, ')
          ..write('name: $name, ')
          ..write('streetNumber: $streetNumber, ')
          ..write('streetName: $streetName, ')
          ..write('city: $city, ')
          ..write('state: $state, ')
          ..write('postalCode: $postalCode, ')
          ..write('country: $country, ')
          ..write('formattedAddress: $formattedAddress, ')
          ..write('placeId: $placeId, ')
          ..write('floorLevel: $floorLevel, ')
          ..write('roomDetails: $roomDetails, ')
          ..write('accessCode: $accessCode, ')
          ..write('locationNotes: $locationNotes, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    locationId,
    latitude,
    longitude,
    accuracyMeters,
    associatedUserId,
    isBedroom,
    name,
    streetNumber,
    streetName,
    city,
    state,
    postalCode,
    country,
    formattedAddress,
    placeId,
    floorLevel,
    roomDetails,
    accessCode,
    locationNotes,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is GeoLocation &&
          other.locationId == this.locationId &&
          other.latitude == this.latitude &&
          other.longitude == this.longitude &&
          other.accuracyMeters == this.accuracyMeters &&
          other.associatedUserId == this.associatedUserId &&
          other.isBedroom == this.isBedroom &&
          other.name == this.name &&
          other.streetNumber == this.streetNumber &&
          other.streetName == this.streetName &&
          other.city == this.city &&
          other.state == this.state &&
          other.postalCode == this.postalCode &&
          other.country == this.country &&
          other.formattedAddress == this.formattedAddress &&
          other.placeId == this.placeId &&
          other.floorLevel == this.floorLevel &&
          other.roomDetails == this.roomDetails &&
          other.accessCode == this.accessCode &&
          other.locationNotes == this.locationNotes &&
          other.createdAt == this.createdAt);
}

class GeoLocationsCompanion extends UpdateCompanion<GeoLocation> {
  final Value<int> locationId;
  final Value<double> latitude;
  final Value<double> longitude;
  final Value<double?> accuracyMeters;
  final Value<String> associatedUserId;
  final Value<bool> isBedroom;
  final Value<String?> name;
  final Value<String?> streetNumber;
  final Value<String?> streetName;
  final Value<String?> city;
  final Value<String?> state;
  final Value<String?> postalCode;
  final Value<String?> country;
  final Value<String?> formattedAddress;
  final Value<String?> placeId;
  final Value<String?> floorLevel;
  final Value<String?> roomDetails;
  final Value<String?> accessCode;
  final Value<String?> locationNotes;
  final Value<DateTime> createdAt;
  const GeoLocationsCompanion({
    this.locationId = const Value.absent(),
    this.latitude = const Value.absent(),
    this.longitude = const Value.absent(),
    this.accuracyMeters = const Value.absent(),
    this.associatedUserId = const Value.absent(),
    this.isBedroom = const Value.absent(),
    this.name = const Value.absent(),
    this.streetNumber = const Value.absent(),
    this.streetName = const Value.absent(),
    this.city = const Value.absent(),
    this.state = const Value.absent(),
    this.postalCode = const Value.absent(),
    this.country = const Value.absent(),
    this.formattedAddress = const Value.absent(),
    this.placeId = const Value.absent(),
    this.floorLevel = const Value.absent(),
    this.roomDetails = const Value.absent(),
    this.accessCode = const Value.absent(),
    this.locationNotes = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  GeoLocationsCompanion.insert({
    this.locationId = const Value.absent(),
    required double latitude,
    required double longitude,
    this.accuracyMeters = const Value.absent(),
    required String associatedUserId,
    this.isBedroom = const Value.absent(),
    this.name = const Value.absent(),
    this.streetNumber = const Value.absent(),
    this.streetName = const Value.absent(),
    this.city = const Value.absent(),
    this.state = const Value.absent(),
    this.postalCode = const Value.absent(),
    this.country = const Value.absent(),
    this.formattedAddress = const Value.absent(),
    this.placeId = const Value.absent(),
    this.floorLevel = const Value.absent(),
    this.roomDetails = const Value.absent(),
    this.accessCode = const Value.absent(),
    this.locationNotes = const Value.absent(),
    this.createdAt = const Value.absent(),
  }) : latitude = Value(latitude),
       longitude = Value(longitude),
       associatedUserId = Value(associatedUserId);
  static Insertable<GeoLocation> custom({
    Expression<int>? locationId,
    Expression<double>? latitude,
    Expression<double>? longitude,
    Expression<double>? accuracyMeters,
    Expression<String>? associatedUserId,
    Expression<bool>? isBedroom,
    Expression<String>? name,
    Expression<String>? streetNumber,
    Expression<String>? streetName,
    Expression<String>? city,
    Expression<String>? state,
    Expression<String>? postalCode,
    Expression<String>? country,
    Expression<String>? formattedAddress,
    Expression<String>? placeId,
    Expression<String>? floorLevel,
    Expression<String>? roomDetails,
    Expression<String>? accessCode,
    Expression<String>? locationNotes,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (locationId != null) 'location_id': locationId,
      if (latitude != null) 'latitude': latitude,
      if (longitude != null) 'longitude': longitude,
      if (accuracyMeters != null) 'accuracy_meters': accuracyMeters,
      if (associatedUserId != null) 'associated_user_id': associatedUserId,
      if (isBedroom != null) 'is_bedroom': isBedroom,
      if (name != null) 'name': name,
      if (streetNumber != null) 'street_number': streetNumber,
      if (streetName != null) 'street_name': streetName,
      if (city != null) 'city': city,
      if (state != null) 'state': state,
      if (postalCode != null) 'postal_code': postalCode,
      if (country != null) 'country': country,
      if (formattedAddress != null) 'formatted_address': formattedAddress,
      if (placeId != null) 'place_id': placeId,
      if (floorLevel != null) 'floor_level': floorLevel,
      if (roomDetails != null) 'room_details': roomDetails,
      if (accessCode != null) 'access_code': accessCode,
      if (locationNotes != null) 'location_notes': locationNotes,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  GeoLocationsCompanion copyWith({
    Value<int>? locationId,
    Value<double>? latitude,
    Value<double>? longitude,
    Value<double?>? accuracyMeters,
    Value<String>? associatedUserId,
    Value<bool>? isBedroom,
    Value<String?>? name,
    Value<String?>? streetNumber,
    Value<String?>? streetName,
    Value<String?>? city,
    Value<String?>? state,
    Value<String?>? postalCode,
    Value<String?>? country,
    Value<String?>? formattedAddress,
    Value<String?>? placeId,
    Value<String?>? floorLevel,
    Value<String?>? roomDetails,
    Value<String?>? accessCode,
    Value<String?>? locationNotes,
    Value<DateTime>? createdAt,
  }) {
    return GeoLocationsCompanion(
      locationId: locationId ?? this.locationId,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      accuracyMeters: accuracyMeters ?? this.accuracyMeters,
      associatedUserId: associatedUserId ?? this.associatedUserId,
      isBedroom: isBedroom ?? this.isBedroom,
      name: name ?? this.name,
      streetNumber: streetNumber ?? this.streetNumber,
      streetName: streetName ?? this.streetName,
      city: city ?? this.city,
      state: state ?? this.state,
      postalCode: postalCode ?? this.postalCode,
      country: country ?? this.country,
      formattedAddress: formattedAddress ?? this.formattedAddress,
      placeId: placeId ?? this.placeId,
      floorLevel: floorLevel ?? this.floorLevel,
      roomDetails: roomDetails ?? this.roomDetails,
      accessCode: accessCode ?? this.accessCode,
      locationNotes: locationNotes ?? this.locationNotes,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (locationId.present) {
      map['location_id'] = Variable<int>(locationId.value);
    }
    if (latitude.present) {
      map['latitude'] = Variable<double>(latitude.value);
    }
    if (longitude.present) {
      map['longitude'] = Variable<double>(longitude.value);
    }
    if (accuracyMeters.present) {
      map['accuracy_meters'] = Variable<double>(accuracyMeters.value);
    }
    if (associatedUserId.present) {
      map['associated_user_id'] = Variable<String>(associatedUserId.value);
    }
    if (isBedroom.present) {
      map['is_bedroom'] = Variable<bool>(isBedroom.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (streetNumber.present) {
      map['street_number'] = Variable<String>(streetNumber.value);
    }
    if (streetName.present) {
      map['street_name'] = Variable<String>(streetName.value);
    }
    if (city.present) {
      map['city'] = Variable<String>(city.value);
    }
    if (state.present) {
      map['state'] = Variable<String>(state.value);
    }
    if (postalCode.present) {
      map['postal_code'] = Variable<String>(postalCode.value);
    }
    if (country.present) {
      map['country'] = Variable<String>(country.value);
    }
    if (formattedAddress.present) {
      map['formatted_address'] = Variable<String>(formattedAddress.value);
    }
    if (placeId.present) {
      map['place_id'] = Variable<String>(placeId.value);
    }
    if (floorLevel.present) {
      map['floor_level'] = Variable<String>(floorLevel.value);
    }
    if (roomDetails.present) {
      map['room_details'] = Variable<String>(roomDetails.value);
    }
    if (accessCode.present) {
      map['access_code'] = Variable<String>(accessCode.value);
    }
    if (locationNotes.present) {
      map['location_notes'] = Variable<String>(locationNotes.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('GeoLocationsCompanion(')
          ..write('locationId: $locationId, ')
          ..write('latitude: $latitude, ')
          ..write('longitude: $longitude, ')
          ..write('accuracyMeters: $accuracyMeters, ')
          ..write('associatedUserId: $associatedUserId, ')
          ..write('isBedroom: $isBedroom, ')
          ..write('name: $name, ')
          ..write('streetNumber: $streetNumber, ')
          ..write('streetName: $streetName, ')
          ..write('city: $city, ')
          ..write('state: $state, ')
          ..write('postalCode: $postalCode, ')
          ..write('country: $country, ')
          ..write('formattedAddress: $formattedAddress, ')
          ..write('placeId: $placeId, ')
          ..write('floorLevel: $floorLevel, ')
          ..write('roomDetails: $roomDetails, ')
          ..write('accessCode: $accessCode, ')
          ..write('locationNotes: $locationNotes, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $SpeakerEmbeddingsTable extends SpeakerEmbeddings
    with TableInfo<$SpeakerEmbeddingsTable, SpeakerEmbedding> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SpeakerEmbeddingsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _speakerNameMeta = const VerificationMeta(
    'speakerName',
  );
  @override
  late final GeneratedColumn<String> speakerName = GeneratedColumn<String>(
    'speaker_name',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 100,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _embeddingMeta = const VerificationMeta(
    'embedding',
  );
  @override
  late final GeneratedColumn<Uint8List> embedding = GeneratedColumn<Uint8List>(
    'embedding',
    aliasedName,
    false,
    type: DriftSqlType.blob,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [id, speakerName, embedding, createdAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'speaker_embeddings';
  @override
  VerificationContext validateIntegrity(
    Insertable<SpeakerEmbedding> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('speaker_name')) {
      context.handle(
        _speakerNameMeta,
        speakerName.isAcceptableOrUnknown(
          data['speaker_name']!,
          _speakerNameMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_speakerNameMeta);
    }
    if (data.containsKey('embedding')) {
      context.handle(
        _embeddingMeta,
        embedding.isAcceptableOrUnknown(data['embedding']!, _embeddingMeta),
      );
    } else if (isInserting) {
      context.missing(_embeddingMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SpeakerEmbedding map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SpeakerEmbedding(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      speakerName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}speaker_name'],
      )!,
      embedding: attachedDatabase.typeMapping.read(
        DriftSqlType.blob,
        data['${effectivePrefix}embedding'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $SpeakerEmbeddingsTable createAlias(String alias) {
    return $SpeakerEmbeddingsTable(attachedDatabase, alias);
  }
}

class SpeakerEmbedding extends DataClass
    implements Insertable<SpeakerEmbedding> {
  final int id;
  final String speakerName;
  final Uint8List embedding;
  final DateTime createdAt;
  const SpeakerEmbedding({
    required this.id,
    required this.speakerName,
    required this.embedding,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['speaker_name'] = Variable<String>(speakerName);
    map['embedding'] = Variable<Uint8List>(embedding);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  SpeakerEmbeddingsCompanion toCompanion(bool nullToAbsent) {
    return SpeakerEmbeddingsCompanion(
      id: Value(id),
      speakerName: Value(speakerName),
      embedding: Value(embedding),
      createdAt: Value(createdAt),
    );
  }

  factory SpeakerEmbedding.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SpeakerEmbedding(
      id: serializer.fromJson<int>(json['id']),
      speakerName: serializer.fromJson<String>(json['speakerName']),
      embedding: serializer.fromJson<Uint8List>(json['embedding']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'speakerName': serializer.toJson<String>(speakerName),
      'embedding': serializer.toJson<Uint8List>(embedding),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  SpeakerEmbedding copyWith({
    int? id,
    String? speakerName,
    Uint8List? embedding,
    DateTime? createdAt,
  }) => SpeakerEmbedding(
    id: id ?? this.id,
    speakerName: speakerName ?? this.speakerName,
    embedding: embedding ?? this.embedding,
    createdAt: createdAt ?? this.createdAt,
  );
  SpeakerEmbedding copyWithCompanion(SpeakerEmbeddingsCompanion data) {
    return SpeakerEmbedding(
      id: data.id.present ? data.id.value : this.id,
      speakerName: data.speakerName.present
          ? data.speakerName.value
          : this.speakerName,
      embedding: data.embedding.present ? data.embedding.value : this.embedding,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SpeakerEmbedding(')
          ..write('id: $id, ')
          ..write('speakerName: $speakerName, ')
          ..write('embedding: $embedding, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    speakerName,
    $driftBlobEquality.hash(embedding),
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SpeakerEmbedding &&
          other.id == this.id &&
          other.speakerName == this.speakerName &&
          $driftBlobEquality.equals(other.embedding, this.embedding) &&
          other.createdAt == this.createdAt);
}

class SpeakerEmbeddingsCompanion extends UpdateCompanion<SpeakerEmbedding> {
  final Value<int> id;
  final Value<String> speakerName;
  final Value<Uint8List> embedding;
  final Value<DateTime> createdAt;
  const SpeakerEmbeddingsCompanion({
    this.id = const Value.absent(),
    this.speakerName = const Value.absent(),
    this.embedding = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  SpeakerEmbeddingsCompanion.insert({
    this.id = const Value.absent(),
    required String speakerName,
    required Uint8List embedding,
    this.createdAt = const Value.absent(),
  }) : speakerName = Value(speakerName),
       embedding = Value(embedding);
  static Insertable<SpeakerEmbedding> custom({
    Expression<int>? id,
    Expression<String>? speakerName,
    Expression<Uint8List>? embedding,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (speakerName != null) 'speaker_name': speakerName,
      if (embedding != null) 'embedding': embedding,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  SpeakerEmbeddingsCompanion copyWith({
    Value<int>? id,
    Value<String>? speakerName,
    Value<Uint8List>? embedding,
    Value<DateTime>? createdAt,
  }) {
    return SpeakerEmbeddingsCompanion(
      id: id ?? this.id,
      speakerName: speakerName ?? this.speakerName,
      embedding: embedding ?? this.embedding,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (speakerName.present) {
      map['speaker_name'] = Variable<String>(speakerName.value);
    }
    if (embedding.present) {
      map['embedding'] = Variable<Uint8List>(embedding.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SpeakerEmbeddingsCompanion(')
          ..write('id: $id, ')
          ..write('speakerName: $speakerName, ')
          ..write('embedding: $embedding, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $ConsentTypesTable extends ConsentTypes
    with TableInfo<$ConsentTypesTable, ConsentType> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ConsentTypesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _consentTypeIdMeta = const VerificationMeta(
    'consentTypeId',
  );
  @override
  late final GeneratedColumn<String> consentTypeId = GeneratedColumn<String>(
    'consent_type_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isMandatoryMeta = const VerificationMeta(
    'isMandatory',
  );
  @override
  late final GeneratedColumn<bool> isMandatory = GeneratedColumn<bool>(
    'is_mandatory',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_mandatory" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _categoryMeta = const VerificationMeta(
    'category',
  );
  @override
  late final GeneratedColumn<String> category = GeneratedColumn<String>(
    'category',
    aliasedName,
    false,
    check: () => const CustomExpression(
      "category IN ('LEGAL', 'PRIVACY', 'SAFETY', 'MARKETING', 'RESEARCH')",
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    consentTypeId,
    name,
    description,
    isMandatory,
    category,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'consent_types';
  @override
  VerificationContext validateIntegrity(
    Insertable<ConsentType> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('consent_type_id')) {
      context.handle(
        _consentTypeIdMeta,
        consentTypeId.isAcceptableOrUnknown(
          data['consent_type_id']!,
          _consentTypeIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_consentTypeIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
      );
    }
    if (data.containsKey('is_mandatory')) {
      context.handle(
        _isMandatoryMeta,
        isMandatory.isAcceptableOrUnknown(
          data['is_mandatory']!,
          _isMandatoryMeta,
        ),
      );
    }
    if (data.containsKey('category')) {
      context.handle(
        _categoryMeta,
        category.isAcceptableOrUnknown(data['category']!, _categoryMeta),
      );
    } else if (isInserting) {
      context.missing(_categoryMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {consentTypeId};
  @override
  ConsentType map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ConsentType(
      consentTypeId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}consent_type_id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      ),
      isMandatory: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_mandatory'],
      )!,
      category: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $ConsentTypesTable createAlias(String alias) {
    return $ConsentTypesTable(attachedDatabase, alias);
  }
}

class ConsentType extends DataClass implements Insertable<ConsentType> {
  final String consentTypeId;
  final String name;
  final String? description;
  final bool isMandatory;
  final String category;
  final DateTime createdAt;
  final DateTime updatedAt;
  const ConsentType({
    required this.consentTypeId,
    required this.name,
    this.description,
    required this.isMandatory,
    required this.category,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['consent_type_id'] = Variable<String>(consentTypeId);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || description != null) {
      map['description'] = Variable<String>(description);
    }
    map['is_mandatory'] = Variable<bool>(isMandatory);
    map['category'] = Variable<String>(category);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  ConsentTypesCompanion toCompanion(bool nullToAbsent) {
    return ConsentTypesCompanion(
      consentTypeId: Value(consentTypeId),
      name: Value(name),
      description: description == null && nullToAbsent
          ? const Value.absent()
          : Value(description),
      isMandatory: Value(isMandatory),
      category: Value(category),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory ConsentType.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ConsentType(
      consentTypeId: serializer.fromJson<String>(json['consentTypeId']),
      name: serializer.fromJson<String>(json['name']),
      description: serializer.fromJson<String?>(json['description']),
      isMandatory: serializer.fromJson<bool>(json['isMandatory']),
      category: serializer.fromJson<String>(json['category']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'consentTypeId': serializer.toJson<String>(consentTypeId),
      'name': serializer.toJson<String>(name),
      'description': serializer.toJson<String?>(description),
      'isMandatory': serializer.toJson<bool>(isMandatory),
      'category': serializer.toJson<String>(category),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  ConsentType copyWith({
    String? consentTypeId,
    String? name,
    Value<String?> description = const Value.absent(),
    bool? isMandatory,
    String? category,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => ConsentType(
    consentTypeId: consentTypeId ?? this.consentTypeId,
    name: name ?? this.name,
    description: description.present ? description.value : this.description,
    isMandatory: isMandatory ?? this.isMandatory,
    category: category ?? this.category,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  ConsentType copyWithCompanion(ConsentTypesCompanion data) {
    return ConsentType(
      consentTypeId: data.consentTypeId.present
          ? data.consentTypeId.value
          : this.consentTypeId,
      name: data.name.present ? data.name.value : this.name,
      description: data.description.present
          ? data.description.value
          : this.description,
      isMandatory: data.isMandatory.present
          ? data.isMandatory.value
          : this.isMandatory,
      category: data.category.present ? data.category.value : this.category,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ConsentType(')
          ..write('consentTypeId: $consentTypeId, ')
          ..write('name: $name, ')
          ..write('description: $description, ')
          ..write('isMandatory: $isMandatory, ')
          ..write('category: $category, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    consentTypeId,
    name,
    description,
    isMandatory,
    category,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ConsentType &&
          other.consentTypeId == this.consentTypeId &&
          other.name == this.name &&
          other.description == this.description &&
          other.isMandatory == this.isMandatory &&
          other.category == this.category &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class ConsentTypesCompanion extends UpdateCompanion<ConsentType> {
  final Value<String> consentTypeId;
  final Value<String> name;
  final Value<String?> description;
  final Value<bool> isMandatory;
  final Value<String> category;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const ConsentTypesCompanion({
    this.consentTypeId = const Value.absent(),
    this.name = const Value.absent(),
    this.description = const Value.absent(),
    this.isMandatory = const Value.absent(),
    this.category = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ConsentTypesCompanion.insert({
    required String consentTypeId,
    required String name,
    this.description = const Value.absent(),
    this.isMandatory = const Value.absent(),
    required String category,
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : consentTypeId = Value(consentTypeId),
       name = Value(name),
       category = Value(category);
  static Insertable<ConsentType> custom({
    Expression<String>? consentTypeId,
    Expression<String>? name,
    Expression<String>? description,
    Expression<bool>? isMandatory,
    Expression<String>? category,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (consentTypeId != null) 'consent_type_id': consentTypeId,
      if (name != null) 'name': name,
      if (description != null) 'description': description,
      if (isMandatory != null) 'is_mandatory': isMandatory,
      if (category != null) 'category': category,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ConsentTypesCompanion copyWith({
    Value<String>? consentTypeId,
    Value<String>? name,
    Value<String?>? description,
    Value<bool>? isMandatory,
    Value<String>? category,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return ConsentTypesCompanion(
      consentTypeId: consentTypeId ?? this.consentTypeId,
      name: name ?? this.name,
      description: description ?? this.description,
      isMandatory: isMandatory ?? this.isMandatory,
      category: category ?? this.category,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (consentTypeId.present) {
      map['consent_type_id'] = Variable<String>(consentTypeId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (isMandatory.present) {
      map['is_mandatory'] = Variable<bool>(isMandatory.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ConsentTypesCompanion(')
          ..write('consentTypeId: $consentTypeId, ')
          ..write('name: $name, ')
          ..write('description: $description, ')
          ..write('isMandatory: $isMandatory, ')
          ..write('category: $category, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ConsentDocumentsTable extends ConsentDocuments
    with TableInfo<$ConsentDocumentsTable, ConsentDocument> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ConsentDocumentsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _documentIdMeta = const VerificationMeta(
    'documentId',
  );
  @override
  late final GeneratedColumn<String> documentId = GeneratedColumn<String>(
    'document_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _consentTypeIdMeta = const VerificationMeta(
    'consentTypeId',
  );
  @override
  late final GeneratedColumn<String> consentTypeId = GeneratedColumn<String>(
    'consent_type_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _versionMeta = const VerificationMeta(
    'version',
  );
  @override
  late final GeneratedColumn<String> version = GeneratedColumn<String>(
    'version',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _contentMeta = const VerificationMeta(
    'content',
  );
  @override
  late final GeneratedColumn<String> content = GeneratedColumn<String>(
    'content',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _summaryMeta = const VerificationMeta(
    'summary',
  );
  @override
  late final GeneratedColumn<String> summary = GeneratedColumn<String>(
    'summary',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _effectiveDateMeta = const VerificationMeta(
    'effectiveDate',
  );
  @override
  late final GeneratedColumn<DateTime> effectiveDate =
      GeneratedColumn<DateTime>(
        'effective_date',
        aliasedName,
        false,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _isActiveMeta = const VerificationMeta(
    'isActive',
  );
  @override
  late final GeneratedColumn<bool> isActive = GeneratedColumn<bool>(
    'is_active',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_active" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _requiresReConsentMeta = const VerificationMeta(
    'requiresReConsent',
  );
  @override
  late final GeneratedColumn<bool> requiresReConsent = GeneratedColumn<bool>(
    'requires_re_consent',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("requires_re_consent" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    documentId,
    consentTypeId,
    version,
    title,
    content,
    summary,
    effectiveDate,
    createdAt,
    isActive,
    requiresReConsent,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'consent_documents';
  @override
  VerificationContext validateIntegrity(
    Insertable<ConsentDocument> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('document_id')) {
      context.handle(
        _documentIdMeta,
        documentId.isAcceptableOrUnknown(data['document_id']!, _documentIdMeta),
      );
    } else if (isInserting) {
      context.missing(_documentIdMeta);
    }
    if (data.containsKey('consent_type_id')) {
      context.handle(
        _consentTypeIdMeta,
        consentTypeId.isAcceptableOrUnknown(
          data['consent_type_id']!,
          _consentTypeIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_consentTypeIdMeta);
    }
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    } else if (isInserting) {
      context.missing(_versionMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('content')) {
      context.handle(
        _contentMeta,
        content.isAcceptableOrUnknown(data['content']!, _contentMeta),
      );
    } else if (isInserting) {
      context.missing(_contentMeta);
    }
    if (data.containsKey('summary')) {
      context.handle(
        _summaryMeta,
        summary.isAcceptableOrUnknown(data['summary']!, _summaryMeta),
      );
    }
    if (data.containsKey('effective_date')) {
      context.handle(
        _effectiveDateMeta,
        effectiveDate.isAcceptableOrUnknown(
          data['effective_date']!,
          _effectiveDateMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_effectiveDateMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('is_active')) {
      context.handle(
        _isActiveMeta,
        isActive.isAcceptableOrUnknown(data['is_active']!, _isActiveMeta),
      );
    }
    if (data.containsKey('requires_re_consent')) {
      context.handle(
        _requiresReConsentMeta,
        requiresReConsent.isAcceptableOrUnknown(
          data['requires_re_consent']!,
          _requiresReConsentMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {documentId};
  @override
  ConsentDocument map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ConsentDocument(
      documentId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}document_id'],
      )!,
      consentTypeId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}consent_type_id'],
      )!,
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}version'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      content: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}content'],
      )!,
      summary: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}summary'],
      ),
      effectiveDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}effective_date'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      isActive: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_active'],
      )!,
      requiresReConsent: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}requires_re_consent'],
      )!,
    );
  }

  @override
  $ConsentDocumentsTable createAlias(String alias) {
    return $ConsentDocumentsTable(attachedDatabase, alias);
  }
}

class ConsentDocument extends DataClass implements Insertable<ConsentDocument> {
  final String documentId;
  final String consentTypeId;
  final String version;
  final String title;
  final String content;
  final String? summary;
  final DateTime effectiveDate;
  final DateTime createdAt;
  final bool isActive;
  final bool requiresReConsent;
  const ConsentDocument({
    required this.documentId,
    required this.consentTypeId,
    required this.version,
    required this.title,
    required this.content,
    this.summary,
    required this.effectiveDate,
    required this.createdAt,
    required this.isActive,
    required this.requiresReConsent,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['document_id'] = Variable<String>(documentId);
    map['consent_type_id'] = Variable<String>(consentTypeId);
    map['version'] = Variable<String>(version);
    map['title'] = Variable<String>(title);
    map['content'] = Variable<String>(content);
    if (!nullToAbsent || summary != null) {
      map['summary'] = Variable<String>(summary);
    }
    map['effective_date'] = Variable<DateTime>(effectiveDate);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['is_active'] = Variable<bool>(isActive);
    map['requires_re_consent'] = Variable<bool>(requiresReConsent);
    return map;
  }

  ConsentDocumentsCompanion toCompanion(bool nullToAbsent) {
    return ConsentDocumentsCompanion(
      documentId: Value(documentId),
      consentTypeId: Value(consentTypeId),
      version: Value(version),
      title: Value(title),
      content: Value(content),
      summary: summary == null && nullToAbsent
          ? const Value.absent()
          : Value(summary),
      effectiveDate: Value(effectiveDate),
      createdAt: Value(createdAt),
      isActive: Value(isActive),
      requiresReConsent: Value(requiresReConsent),
    );
  }

  factory ConsentDocument.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ConsentDocument(
      documentId: serializer.fromJson<String>(json['documentId']),
      consentTypeId: serializer.fromJson<String>(json['consentTypeId']),
      version: serializer.fromJson<String>(json['version']),
      title: serializer.fromJson<String>(json['title']),
      content: serializer.fromJson<String>(json['content']),
      summary: serializer.fromJson<String?>(json['summary']),
      effectiveDate: serializer.fromJson<DateTime>(json['effectiveDate']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      isActive: serializer.fromJson<bool>(json['isActive']),
      requiresReConsent: serializer.fromJson<bool>(json['requiresReConsent']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'documentId': serializer.toJson<String>(documentId),
      'consentTypeId': serializer.toJson<String>(consentTypeId),
      'version': serializer.toJson<String>(version),
      'title': serializer.toJson<String>(title),
      'content': serializer.toJson<String>(content),
      'summary': serializer.toJson<String?>(summary),
      'effectiveDate': serializer.toJson<DateTime>(effectiveDate),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'isActive': serializer.toJson<bool>(isActive),
      'requiresReConsent': serializer.toJson<bool>(requiresReConsent),
    };
  }

  ConsentDocument copyWith({
    String? documentId,
    String? consentTypeId,
    String? version,
    String? title,
    String? content,
    Value<String?> summary = const Value.absent(),
    DateTime? effectiveDate,
    DateTime? createdAt,
    bool? isActive,
    bool? requiresReConsent,
  }) => ConsentDocument(
    documentId: documentId ?? this.documentId,
    consentTypeId: consentTypeId ?? this.consentTypeId,
    version: version ?? this.version,
    title: title ?? this.title,
    content: content ?? this.content,
    summary: summary.present ? summary.value : this.summary,
    effectiveDate: effectiveDate ?? this.effectiveDate,
    createdAt: createdAt ?? this.createdAt,
    isActive: isActive ?? this.isActive,
    requiresReConsent: requiresReConsent ?? this.requiresReConsent,
  );
  ConsentDocument copyWithCompanion(ConsentDocumentsCompanion data) {
    return ConsentDocument(
      documentId: data.documentId.present
          ? data.documentId.value
          : this.documentId,
      consentTypeId: data.consentTypeId.present
          ? data.consentTypeId.value
          : this.consentTypeId,
      version: data.version.present ? data.version.value : this.version,
      title: data.title.present ? data.title.value : this.title,
      content: data.content.present ? data.content.value : this.content,
      summary: data.summary.present ? data.summary.value : this.summary,
      effectiveDate: data.effectiveDate.present
          ? data.effectiveDate.value
          : this.effectiveDate,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      isActive: data.isActive.present ? data.isActive.value : this.isActive,
      requiresReConsent: data.requiresReConsent.present
          ? data.requiresReConsent.value
          : this.requiresReConsent,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ConsentDocument(')
          ..write('documentId: $documentId, ')
          ..write('consentTypeId: $consentTypeId, ')
          ..write('version: $version, ')
          ..write('title: $title, ')
          ..write('content: $content, ')
          ..write('summary: $summary, ')
          ..write('effectiveDate: $effectiveDate, ')
          ..write('createdAt: $createdAt, ')
          ..write('isActive: $isActive, ')
          ..write('requiresReConsent: $requiresReConsent')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    documentId,
    consentTypeId,
    version,
    title,
    content,
    summary,
    effectiveDate,
    createdAt,
    isActive,
    requiresReConsent,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ConsentDocument &&
          other.documentId == this.documentId &&
          other.consentTypeId == this.consentTypeId &&
          other.version == this.version &&
          other.title == this.title &&
          other.content == this.content &&
          other.summary == this.summary &&
          other.effectiveDate == this.effectiveDate &&
          other.createdAt == this.createdAt &&
          other.isActive == this.isActive &&
          other.requiresReConsent == this.requiresReConsent);
}

class ConsentDocumentsCompanion extends UpdateCompanion<ConsentDocument> {
  final Value<String> documentId;
  final Value<String> consentTypeId;
  final Value<String> version;
  final Value<String> title;
  final Value<String> content;
  final Value<String?> summary;
  final Value<DateTime> effectiveDate;
  final Value<DateTime> createdAt;
  final Value<bool> isActive;
  final Value<bool> requiresReConsent;
  final Value<int> rowid;
  const ConsentDocumentsCompanion({
    this.documentId = const Value.absent(),
    this.consentTypeId = const Value.absent(),
    this.version = const Value.absent(),
    this.title = const Value.absent(),
    this.content = const Value.absent(),
    this.summary = const Value.absent(),
    this.effectiveDate = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.isActive = const Value.absent(),
    this.requiresReConsent = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ConsentDocumentsCompanion.insert({
    required String documentId,
    required String consentTypeId,
    required String version,
    required String title,
    required String content,
    this.summary = const Value.absent(),
    required DateTime effectiveDate,
    this.createdAt = const Value.absent(),
    this.isActive = const Value.absent(),
    this.requiresReConsent = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : documentId = Value(documentId),
       consentTypeId = Value(consentTypeId),
       version = Value(version),
       title = Value(title),
       content = Value(content),
       effectiveDate = Value(effectiveDate);
  static Insertable<ConsentDocument> custom({
    Expression<String>? documentId,
    Expression<String>? consentTypeId,
    Expression<String>? version,
    Expression<String>? title,
    Expression<String>? content,
    Expression<String>? summary,
    Expression<DateTime>? effectiveDate,
    Expression<DateTime>? createdAt,
    Expression<bool>? isActive,
    Expression<bool>? requiresReConsent,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (documentId != null) 'document_id': documentId,
      if (consentTypeId != null) 'consent_type_id': consentTypeId,
      if (version != null) 'version': version,
      if (title != null) 'title': title,
      if (content != null) 'content': content,
      if (summary != null) 'summary': summary,
      if (effectiveDate != null) 'effective_date': effectiveDate,
      if (createdAt != null) 'created_at': createdAt,
      if (isActive != null) 'is_active': isActive,
      if (requiresReConsent != null) 'requires_re_consent': requiresReConsent,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ConsentDocumentsCompanion copyWith({
    Value<String>? documentId,
    Value<String>? consentTypeId,
    Value<String>? version,
    Value<String>? title,
    Value<String>? content,
    Value<String?>? summary,
    Value<DateTime>? effectiveDate,
    Value<DateTime>? createdAt,
    Value<bool>? isActive,
    Value<bool>? requiresReConsent,
    Value<int>? rowid,
  }) {
    return ConsentDocumentsCompanion(
      documentId: documentId ?? this.documentId,
      consentTypeId: consentTypeId ?? this.consentTypeId,
      version: version ?? this.version,
      title: title ?? this.title,
      content: content ?? this.content,
      summary: summary ?? this.summary,
      effectiveDate: effectiveDate ?? this.effectiveDate,
      createdAt: createdAt ?? this.createdAt,
      isActive: isActive ?? this.isActive,
      requiresReConsent: requiresReConsent ?? this.requiresReConsent,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (documentId.present) {
      map['document_id'] = Variable<String>(documentId.value);
    }
    if (consentTypeId.present) {
      map['consent_type_id'] = Variable<String>(consentTypeId.value);
    }
    if (version.present) {
      map['version'] = Variable<String>(version.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (content.present) {
      map['content'] = Variable<String>(content.value);
    }
    if (summary.present) {
      map['summary'] = Variable<String>(summary.value);
    }
    if (effectiveDate.present) {
      map['effective_date'] = Variable<DateTime>(effectiveDate.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (isActive.present) {
      map['is_active'] = Variable<bool>(isActive.value);
    }
    if (requiresReConsent.present) {
      map['requires_re_consent'] = Variable<bool>(requiresReConsent.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ConsentDocumentsCompanion(')
          ..write('documentId: $documentId, ')
          ..write('consentTypeId: $consentTypeId, ')
          ..write('version: $version, ')
          ..write('title: $title, ')
          ..write('content: $content, ')
          ..write('summary: $summary, ')
          ..write('effectiveDate: $effectiveDate, ')
          ..write('createdAt: $createdAt, ')
          ..write('isActive: $isActive, ')
          ..write('requiresReConsent: $requiresReConsent, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $UserConsentsTable extends UserConsents
    with TableInfo<$UserConsentsTable, UserConsent> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $UserConsentsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _consentIdMeta = const VerificationMeta(
    'consentId',
  );
  @override
  late final GeneratedColumn<String> consentId = GeneratedColumn<String>(
    'consent_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
    'user_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _documentIdMeta = const VerificationMeta(
    'documentId',
  );
  @override
  late final GeneratedColumn<String> documentId = GeneratedColumn<String>(
    'document_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _actionMeta = const VerificationMeta('action');
  @override
  late final GeneratedColumn<String> action = GeneratedColumn<String>(
    'action',
    aliasedName,
    false,
    check: () => const CustomExpression(
      "action IN ('ACCEPTED', 'DECLINED', 'WITHDRAWN', 'EXPIRED')",
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _timestampMeta = const VerificationMeta(
    'timestamp',
  );
  @override
  late final GeneratedColumn<DateTime> timestamp = GeneratedColumn<DateTime>(
    'timestamp',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ipAddressMeta = const VerificationMeta(
    'ipAddress',
  );
  @override
  late final GeneratedColumn<String> ipAddress = GeneratedColumn<String>(
    'ip_address',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _deviceIdMeta = const VerificationMeta(
    'deviceId',
  );
  @override
  late final GeneratedColumn<String> deviceId = GeneratedColumn<String>(
    'device_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _deviceInfoMeta = const VerificationMeta(
    'deviceInfo',
  );
  @override
  late final GeneratedColumn<String> deviceInfo = GeneratedColumn<String>(
    'device_info',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _locationLatMeta = const VerificationMeta(
    'locationLat',
  );
  @override
  late final GeneratedColumn<double> locationLat = GeneratedColumn<double>(
    'location_lat',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _locationLonMeta = const VerificationMeta(
    'locationLon',
  );
  @override
  late final GeneratedColumn<double> locationLon = GeneratedColumn<double>(
    'location_lon',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _methodMeta = const VerificationMeta('method');
  @override
  late final GeneratedColumn<String> method = GeneratedColumn<String>(
    'method',
    aliasedName,
    false,
    check: () => const CustomExpression(
      "method IN ('CHECKBOX', 'BUTTON', 'SIGNATURE', 'VOICE', 'BIOMETRIC', 'AUTOMATIC')",
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _serverConsentIdMeta = const VerificationMeta(
    'serverConsentId',
  );
  @override
  late final GeneratedColumn<String> serverConsentId = GeneratedColumn<String>(
    'server_consent_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _syncStatusMeta = const VerificationMeta(
    'syncStatus',
  );
  @override
  late final GeneratedColumn<String> syncStatus = GeneratedColumn<String>(
    'sync_status',
    aliasedName,
    false,
    check: () => const CustomExpression(
      "sync_status IN ('PENDING', 'SYNCED', 'FAILED')",
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('PENDING'),
  );
  static const VerificationMeta _syncAttemptsMeta = const VerificationMeta(
    'syncAttempts',
  );
  @override
  late final GeneratedColumn<int> syncAttempts = GeneratedColumn<int>(
    'sync_attempts',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _lastSyncAttemptMeta = const VerificationMeta(
    'lastSyncAttempt',
  );
  @override
  late final GeneratedColumn<DateTime> lastSyncAttempt =
      GeneratedColumn<DateTime>(
        'last_sync_attempt',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _syncErrorMeta = const VerificationMeta(
    'syncError',
  );
  @override
  late final GeneratedColumn<String> syncError = GeneratedColumn<String>(
    'sync_error',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtLocalMeta = const VerificationMeta(
    'createdAtLocal',
  );
  @override
  late final GeneratedColumn<DateTime> createdAtLocal =
      GeneratedColumn<DateTime>(
        'created_at_local',
        aliasedName,
        false,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
        defaultValue: currentDateAndTime,
      );
  @override
  List<GeneratedColumn> get $columns => [
    consentId,
    userId,
    documentId,
    action,
    timestamp,
    ipAddress,
    deviceId,
    deviceInfo,
    locationLat,
    locationLon,
    method,
    serverConsentId,
    syncStatus,
    syncAttempts,
    lastSyncAttempt,
    syncError,
    createdAtLocal,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'user_consents';
  @override
  VerificationContext validateIntegrity(
    Insertable<UserConsent> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('consent_id')) {
      context.handle(
        _consentIdMeta,
        consentId.isAcceptableOrUnknown(data['consent_id']!, _consentIdMeta),
      );
    } else if (isInserting) {
      context.missing(_consentIdMeta);
    }
    if (data.containsKey('user_id')) {
      context.handle(
        _userIdMeta,
        userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta),
      );
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('document_id')) {
      context.handle(
        _documentIdMeta,
        documentId.isAcceptableOrUnknown(data['document_id']!, _documentIdMeta),
      );
    } else if (isInserting) {
      context.missing(_documentIdMeta);
    }
    if (data.containsKey('action')) {
      context.handle(
        _actionMeta,
        action.isAcceptableOrUnknown(data['action']!, _actionMeta),
      );
    } else if (isInserting) {
      context.missing(_actionMeta);
    }
    if (data.containsKey('timestamp')) {
      context.handle(
        _timestampMeta,
        timestamp.isAcceptableOrUnknown(data['timestamp']!, _timestampMeta),
      );
    } else if (isInserting) {
      context.missing(_timestampMeta);
    }
    if (data.containsKey('ip_address')) {
      context.handle(
        _ipAddressMeta,
        ipAddress.isAcceptableOrUnknown(data['ip_address']!, _ipAddressMeta),
      );
    }
    if (data.containsKey('device_id')) {
      context.handle(
        _deviceIdMeta,
        deviceId.isAcceptableOrUnknown(data['device_id']!, _deviceIdMeta),
      );
    }
    if (data.containsKey('device_info')) {
      context.handle(
        _deviceInfoMeta,
        deviceInfo.isAcceptableOrUnknown(data['device_info']!, _deviceInfoMeta),
      );
    }
    if (data.containsKey('location_lat')) {
      context.handle(
        _locationLatMeta,
        locationLat.isAcceptableOrUnknown(
          data['location_lat']!,
          _locationLatMeta,
        ),
      );
    }
    if (data.containsKey('location_lon')) {
      context.handle(
        _locationLonMeta,
        locationLon.isAcceptableOrUnknown(
          data['location_lon']!,
          _locationLonMeta,
        ),
      );
    }
    if (data.containsKey('method')) {
      context.handle(
        _methodMeta,
        method.isAcceptableOrUnknown(data['method']!, _methodMeta),
      );
    } else if (isInserting) {
      context.missing(_methodMeta);
    }
    if (data.containsKey('server_consent_id')) {
      context.handle(
        _serverConsentIdMeta,
        serverConsentId.isAcceptableOrUnknown(
          data['server_consent_id']!,
          _serverConsentIdMeta,
        ),
      );
    }
    if (data.containsKey('sync_status')) {
      context.handle(
        _syncStatusMeta,
        syncStatus.isAcceptableOrUnknown(data['sync_status']!, _syncStatusMeta),
      );
    }
    if (data.containsKey('sync_attempts')) {
      context.handle(
        _syncAttemptsMeta,
        syncAttempts.isAcceptableOrUnknown(
          data['sync_attempts']!,
          _syncAttemptsMeta,
        ),
      );
    }
    if (data.containsKey('last_sync_attempt')) {
      context.handle(
        _lastSyncAttemptMeta,
        lastSyncAttempt.isAcceptableOrUnknown(
          data['last_sync_attempt']!,
          _lastSyncAttemptMeta,
        ),
      );
    }
    if (data.containsKey('sync_error')) {
      context.handle(
        _syncErrorMeta,
        syncError.isAcceptableOrUnknown(data['sync_error']!, _syncErrorMeta),
      );
    }
    if (data.containsKey('created_at_local')) {
      context.handle(
        _createdAtLocalMeta,
        createdAtLocal.isAcceptableOrUnknown(
          data['created_at_local']!,
          _createdAtLocalMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {consentId};
  @override
  UserConsent map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return UserConsent(
      consentId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}consent_id'],
      )!,
      userId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_id'],
      )!,
      documentId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}document_id'],
      )!,
      action: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}action'],
      )!,
      timestamp: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}timestamp'],
      )!,
      ipAddress: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ip_address'],
      ),
      deviceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}device_id'],
      ),
      deviceInfo: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}device_info'],
      ),
      locationLat: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}location_lat'],
      ),
      locationLon: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}location_lon'],
      ),
      method: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}method'],
      )!,
      serverConsentId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}server_consent_id'],
      ),
      syncStatus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sync_status'],
      )!,
      syncAttempts: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sync_attempts'],
      )!,
      lastSyncAttempt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_sync_attempt'],
      ),
      syncError: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sync_error'],
      ),
      createdAtLocal: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at_local'],
      )!,
    );
  }

  @override
  $UserConsentsTable createAlias(String alias) {
    return $UserConsentsTable(attachedDatabase, alias);
  }
}

class UserConsent extends DataClass implements Insertable<UserConsent> {
  final String consentId;
  final String userId;
  final String documentId;
  final String action;
  final DateTime timestamp;
  final String? ipAddress;
  final String? deviceId;
  final String? deviceInfo;
  final double? locationLat;
  final double? locationLon;
  final String method;
  final String? serverConsentId;
  final String syncStatus;
  final int syncAttempts;
  final DateTime? lastSyncAttempt;
  final String? syncError;
  final DateTime createdAtLocal;
  const UserConsent({
    required this.consentId,
    required this.userId,
    required this.documentId,
    required this.action,
    required this.timestamp,
    this.ipAddress,
    this.deviceId,
    this.deviceInfo,
    this.locationLat,
    this.locationLon,
    required this.method,
    this.serverConsentId,
    required this.syncStatus,
    required this.syncAttempts,
    this.lastSyncAttempt,
    this.syncError,
    required this.createdAtLocal,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['consent_id'] = Variable<String>(consentId);
    map['user_id'] = Variable<String>(userId);
    map['document_id'] = Variable<String>(documentId);
    map['action'] = Variable<String>(action);
    map['timestamp'] = Variable<DateTime>(timestamp);
    if (!nullToAbsent || ipAddress != null) {
      map['ip_address'] = Variable<String>(ipAddress);
    }
    if (!nullToAbsent || deviceId != null) {
      map['device_id'] = Variable<String>(deviceId);
    }
    if (!nullToAbsent || deviceInfo != null) {
      map['device_info'] = Variable<String>(deviceInfo);
    }
    if (!nullToAbsent || locationLat != null) {
      map['location_lat'] = Variable<double>(locationLat);
    }
    if (!nullToAbsent || locationLon != null) {
      map['location_lon'] = Variable<double>(locationLon);
    }
    map['method'] = Variable<String>(method);
    if (!nullToAbsent || serverConsentId != null) {
      map['server_consent_id'] = Variable<String>(serverConsentId);
    }
    map['sync_status'] = Variable<String>(syncStatus);
    map['sync_attempts'] = Variable<int>(syncAttempts);
    if (!nullToAbsent || lastSyncAttempt != null) {
      map['last_sync_attempt'] = Variable<DateTime>(lastSyncAttempt);
    }
    if (!nullToAbsent || syncError != null) {
      map['sync_error'] = Variable<String>(syncError);
    }
    map['created_at_local'] = Variable<DateTime>(createdAtLocal);
    return map;
  }

  UserConsentsCompanion toCompanion(bool nullToAbsent) {
    return UserConsentsCompanion(
      consentId: Value(consentId),
      userId: Value(userId),
      documentId: Value(documentId),
      action: Value(action),
      timestamp: Value(timestamp),
      ipAddress: ipAddress == null && nullToAbsent
          ? const Value.absent()
          : Value(ipAddress),
      deviceId: deviceId == null && nullToAbsent
          ? const Value.absent()
          : Value(deviceId),
      deviceInfo: deviceInfo == null && nullToAbsent
          ? const Value.absent()
          : Value(deviceInfo),
      locationLat: locationLat == null && nullToAbsent
          ? const Value.absent()
          : Value(locationLat),
      locationLon: locationLon == null && nullToAbsent
          ? const Value.absent()
          : Value(locationLon),
      method: Value(method),
      serverConsentId: serverConsentId == null && nullToAbsent
          ? const Value.absent()
          : Value(serverConsentId),
      syncStatus: Value(syncStatus),
      syncAttempts: Value(syncAttempts),
      lastSyncAttempt: lastSyncAttempt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastSyncAttempt),
      syncError: syncError == null && nullToAbsent
          ? const Value.absent()
          : Value(syncError),
      createdAtLocal: Value(createdAtLocal),
    );
  }

  factory UserConsent.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return UserConsent(
      consentId: serializer.fromJson<String>(json['consentId']),
      userId: serializer.fromJson<String>(json['userId']),
      documentId: serializer.fromJson<String>(json['documentId']),
      action: serializer.fromJson<String>(json['action']),
      timestamp: serializer.fromJson<DateTime>(json['timestamp']),
      ipAddress: serializer.fromJson<String?>(json['ipAddress']),
      deviceId: serializer.fromJson<String?>(json['deviceId']),
      deviceInfo: serializer.fromJson<String?>(json['deviceInfo']),
      locationLat: serializer.fromJson<double?>(json['locationLat']),
      locationLon: serializer.fromJson<double?>(json['locationLon']),
      method: serializer.fromJson<String>(json['method']),
      serverConsentId: serializer.fromJson<String?>(json['serverConsentId']),
      syncStatus: serializer.fromJson<String>(json['syncStatus']),
      syncAttempts: serializer.fromJson<int>(json['syncAttempts']),
      lastSyncAttempt: serializer.fromJson<DateTime?>(json['lastSyncAttempt']),
      syncError: serializer.fromJson<String?>(json['syncError']),
      createdAtLocal: serializer.fromJson<DateTime>(json['createdAtLocal']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'consentId': serializer.toJson<String>(consentId),
      'userId': serializer.toJson<String>(userId),
      'documentId': serializer.toJson<String>(documentId),
      'action': serializer.toJson<String>(action),
      'timestamp': serializer.toJson<DateTime>(timestamp),
      'ipAddress': serializer.toJson<String?>(ipAddress),
      'deviceId': serializer.toJson<String?>(deviceId),
      'deviceInfo': serializer.toJson<String?>(deviceInfo),
      'locationLat': serializer.toJson<double?>(locationLat),
      'locationLon': serializer.toJson<double?>(locationLon),
      'method': serializer.toJson<String>(method),
      'serverConsentId': serializer.toJson<String?>(serverConsentId),
      'syncStatus': serializer.toJson<String>(syncStatus),
      'syncAttempts': serializer.toJson<int>(syncAttempts),
      'lastSyncAttempt': serializer.toJson<DateTime?>(lastSyncAttempt),
      'syncError': serializer.toJson<String?>(syncError),
      'createdAtLocal': serializer.toJson<DateTime>(createdAtLocal),
    };
  }

  UserConsent copyWith({
    String? consentId,
    String? userId,
    String? documentId,
    String? action,
    DateTime? timestamp,
    Value<String?> ipAddress = const Value.absent(),
    Value<String?> deviceId = const Value.absent(),
    Value<String?> deviceInfo = const Value.absent(),
    Value<double?> locationLat = const Value.absent(),
    Value<double?> locationLon = const Value.absent(),
    String? method,
    Value<String?> serverConsentId = const Value.absent(),
    String? syncStatus,
    int? syncAttempts,
    Value<DateTime?> lastSyncAttempt = const Value.absent(),
    Value<String?> syncError = const Value.absent(),
    DateTime? createdAtLocal,
  }) => UserConsent(
    consentId: consentId ?? this.consentId,
    userId: userId ?? this.userId,
    documentId: documentId ?? this.documentId,
    action: action ?? this.action,
    timestamp: timestamp ?? this.timestamp,
    ipAddress: ipAddress.present ? ipAddress.value : this.ipAddress,
    deviceId: deviceId.present ? deviceId.value : this.deviceId,
    deviceInfo: deviceInfo.present ? deviceInfo.value : this.deviceInfo,
    locationLat: locationLat.present ? locationLat.value : this.locationLat,
    locationLon: locationLon.present ? locationLon.value : this.locationLon,
    method: method ?? this.method,
    serverConsentId: serverConsentId.present
        ? serverConsentId.value
        : this.serverConsentId,
    syncStatus: syncStatus ?? this.syncStatus,
    syncAttempts: syncAttempts ?? this.syncAttempts,
    lastSyncAttempt: lastSyncAttempt.present
        ? lastSyncAttempt.value
        : this.lastSyncAttempt,
    syncError: syncError.present ? syncError.value : this.syncError,
    createdAtLocal: createdAtLocal ?? this.createdAtLocal,
  );
  UserConsent copyWithCompanion(UserConsentsCompanion data) {
    return UserConsent(
      consentId: data.consentId.present ? data.consentId.value : this.consentId,
      userId: data.userId.present ? data.userId.value : this.userId,
      documentId: data.documentId.present
          ? data.documentId.value
          : this.documentId,
      action: data.action.present ? data.action.value : this.action,
      timestamp: data.timestamp.present ? data.timestamp.value : this.timestamp,
      ipAddress: data.ipAddress.present ? data.ipAddress.value : this.ipAddress,
      deviceId: data.deviceId.present ? data.deviceId.value : this.deviceId,
      deviceInfo: data.deviceInfo.present
          ? data.deviceInfo.value
          : this.deviceInfo,
      locationLat: data.locationLat.present
          ? data.locationLat.value
          : this.locationLat,
      locationLon: data.locationLon.present
          ? data.locationLon.value
          : this.locationLon,
      method: data.method.present ? data.method.value : this.method,
      serverConsentId: data.serverConsentId.present
          ? data.serverConsentId.value
          : this.serverConsentId,
      syncStatus: data.syncStatus.present
          ? data.syncStatus.value
          : this.syncStatus,
      syncAttempts: data.syncAttempts.present
          ? data.syncAttempts.value
          : this.syncAttempts,
      lastSyncAttempt: data.lastSyncAttempt.present
          ? data.lastSyncAttempt.value
          : this.lastSyncAttempt,
      syncError: data.syncError.present ? data.syncError.value : this.syncError,
      createdAtLocal: data.createdAtLocal.present
          ? data.createdAtLocal.value
          : this.createdAtLocal,
    );
  }

  @override
  String toString() {
    return (StringBuffer('UserConsent(')
          ..write('consentId: $consentId, ')
          ..write('userId: $userId, ')
          ..write('documentId: $documentId, ')
          ..write('action: $action, ')
          ..write('timestamp: $timestamp, ')
          ..write('ipAddress: $ipAddress, ')
          ..write('deviceId: $deviceId, ')
          ..write('deviceInfo: $deviceInfo, ')
          ..write('locationLat: $locationLat, ')
          ..write('locationLon: $locationLon, ')
          ..write('method: $method, ')
          ..write('serverConsentId: $serverConsentId, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('syncAttempts: $syncAttempts, ')
          ..write('lastSyncAttempt: $lastSyncAttempt, ')
          ..write('syncError: $syncError, ')
          ..write('createdAtLocal: $createdAtLocal')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    consentId,
    userId,
    documentId,
    action,
    timestamp,
    ipAddress,
    deviceId,
    deviceInfo,
    locationLat,
    locationLon,
    method,
    serverConsentId,
    syncStatus,
    syncAttempts,
    lastSyncAttempt,
    syncError,
    createdAtLocal,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is UserConsent &&
          other.consentId == this.consentId &&
          other.userId == this.userId &&
          other.documentId == this.documentId &&
          other.action == this.action &&
          other.timestamp == this.timestamp &&
          other.ipAddress == this.ipAddress &&
          other.deviceId == this.deviceId &&
          other.deviceInfo == this.deviceInfo &&
          other.locationLat == this.locationLat &&
          other.locationLon == this.locationLon &&
          other.method == this.method &&
          other.serverConsentId == this.serverConsentId &&
          other.syncStatus == this.syncStatus &&
          other.syncAttempts == this.syncAttempts &&
          other.lastSyncAttempt == this.lastSyncAttempt &&
          other.syncError == this.syncError &&
          other.createdAtLocal == this.createdAtLocal);
}

class UserConsentsCompanion extends UpdateCompanion<UserConsent> {
  final Value<String> consentId;
  final Value<String> userId;
  final Value<String> documentId;
  final Value<String> action;
  final Value<DateTime> timestamp;
  final Value<String?> ipAddress;
  final Value<String?> deviceId;
  final Value<String?> deviceInfo;
  final Value<double?> locationLat;
  final Value<double?> locationLon;
  final Value<String> method;
  final Value<String?> serverConsentId;
  final Value<String> syncStatus;
  final Value<int> syncAttempts;
  final Value<DateTime?> lastSyncAttempt;
  final Value<String?> syncError;
  final Value<DateTime> createdAtLocal;
  final Value<int> rowid;
  const UserConsentsCompanion({
    this.consentId = const Value.absent(),
    this.userId = const Value.absent(),
    this.documentId = const Value.absent(),
    this.action = const Value.absent(),
    this.timestamp = const Value.absent(),
    this.ipAddress = const Value.absent(),
    this.deviceId = const Value.absent(),
    this.deviceInfo = const Value.absent(),
    this.locationLat = const Value.absent(),
    this.locationLon = const Value.absent(),
    this.method = const Value.absent(),
    this.serverConsentId = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.syncAttempts = const Value.absent(),
    this.lastSyncAttempt = const Value.absent(),
    this.syncError = const Value.absent(),
    this.createdAtLocal = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  UserConsentsCompanion.insert({
    required String consentId,
    required String userId,
    required String documentId,
    required String action,
    required DateTime timestamp,
    this.ipAddress = const Value.absent(),
    this.deviceId = const Value.absent(),
    this.deviceInfo = const Value.absent(),
    this.locationLat = const Value.absent(),
    this.locationLon = const Value.absent(),
    required String method,
    this.serverConsentId = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.syncAttempts = const Value.absent(),
    this.lastSyncAttempt = const Value.absent(),
    this.syncError = const Value.absent(),
    this.createdAtLocal = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : consentId = Value(consentId),
       userId = Value(userId),
       documentId = Value(documentId),
       action = Value(action),
       timestamp = Value(timestamp),
       method = Value(method);
  static Insertable<UserConsent> custom({
    Expression<String>? consentId,
    Expression<String>? userId,
    Expression<String>? documentId,
    Expression<String>? action,
    Expression<DateTime>? timestamp,
    Expression<String>? ipAddress,
    Expression<String>? deviceId,
    Expression<String>? deviceInfo,
    Expression<double>? locationLat,
    Expression<double>? locationLon,
    Expression<String>? method,
    Expression<String>? serverConsentId,
    Expression<String>? syncStatus,
    Expression<int>? syncAttempts,
    Expression<DateTime>? lastSyncAttempt,
    Expression<String>? syncError,
    Expression<DateTime>? createdAtLocal,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (consentId != null) 'consent_id': consentId,
      if (userId != null) 'user_id': userId,
      if (documentId != null) 'document_id': documentId,
      if (action != null) 'action': action,
      if (timestamp != null) 'timestamp': timestamp,
      if (ipAddress != null) 'ip_address': ipAddress,
      if (deviceId != null) 'device_id': deviceId,
      if (deviceInfo != null) 'device_info': deviceInfo,
      if (locationLat != null) 'location_lat': locationLat,
      if (locationLon != null) 'location_lon': locationLon,
      if (method != null) 'method': method,
      if (serverConsentId != null) 'server_consent_id': serverConsentId,
      if (syncStatus != null) 'sync_status': syncStatus,
      if (syncAttempts != null) 'sync_attempts': syncAttempts,
      if (lastSyncAttempt != null) 'last_sync_attempt': lastSyncAttempt,
      if (syncError != null) 'sync_error': syncError,
      if (createdAtLocal != null) 'created_at_local': createdAtLocal,
      if (rowid != null) 'rowid': rowid,
    });
  }

  UserConsentsCompanion copyWith({
    Value<String>? consentId,
    Value<String>? userId,
    Value<String>? documentId,
    Value<String>? action,
    Value<DateTime>? timestamp,
    Value<String?>? ipAddress,
    Value<String?>? deviceId,
    Value<String?>? deviceInfo,
    Value<double?>? locationLat,
    Value<double?>? locationLon,
    Value<String>? method,
    Value<String?>? serverConsentId,
    Value<String>? syncStatus,
    Value<int>? syncAttempts,
    Value<DateTime?>? lastSyncAttempt,
    Value<String?>? syncError,
    Value<DateTime>? createdAtLocal,
    Value<int>? rowid,
  }) {
    return UserConsentsCompanion(
      consentId: consentId ?? this.consentId,
      userId: userId ?? this.userId,
      documentId: documentId ?? this.documentId,
      action: action ?? this.action,
      timestamp: timestamp ?? this.timestamp,
      ipAddress: ipAddress ?? this.ipAddress,
      deviceId: deviceId ?? this.deviceId,
      deviceInfo: deviceInfo ?? this.deviceInfo,
      locationLat: locationLat ?? this.locationLat,
      locationLon: locationLon ?? this.locationLon,
      method: method ?? this.method,
      serverConsentId: serverConsentId ?? this.serverConsentId,
      syncStatus: syncStatus ?? this.syncStatus,
      syncAttempts: syncAttempts ?? this.syncAttempts,
      lastSyncAttempt: lastSyncAttempt ?? this.lastSyncAttempt,
      syncError: syncError ?? this.syncError,
      createdAtLocal: createdAtLocal ?? this.createdAtLocal,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (consentId.present) {
      map['consent_id'] = Variable<String>(consentId.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (documentId.present) {
      map['document_id'] = Variable<String>(documentId.value);
    }
    if (action.present) {
      map['action'] = Variable<String>(action.value);
    }
    if (timestamp.present) {
      map['timestamp'] = Variable<DateTime>(timestamp.value);
    }
    if (ipAddress.present) {
      map['ip_address'] = Variable<String>(ipAddress.value);
    }
    if (deviceId.present) {
      map['device_id'] = Variable<String>(deviceId.value);
    }
    if (deviceInfo.present) {
      map['device_info'] = Variable<String>(deviceInfo.value);
    }
    if (locationLat.present) {
      map['location_lat'] = Variable<double>(locationLat.value);
    }
    if (locationLon.present) {
      map['location_lon'] = Variable<double>(locationLon.value);
    }
    if (method.present) {
      map['method'] = Variable<String>(method.value);
    }
    if (serverConsentId.present) {
      map['server_consent_id'] = Variable<String>(serverConsentId.value);
    }
    if (syncStatus.present) {
      map['sync_status'] = Variable<String>(syncStatus.value);
    }
    if (syncAttempts.present) {
      map['sync_attempts'] = Variable<int>(syncAttempts.value);
    }
    if (lastSyncAttempt.present) {
      map['last_sync_attempt'] = Variable<DateTime>(lastSyncAttempt.value);
    }
    if (syncError.present) {
      map['sync_error'] = Variable<String>(syncError.value);
    }
    if (createdAtLocal.present) {
      map['created_at_local'] = Variable<DateTime>(createdAtLocal.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('UserConsentsCompanion(')
          ..write('consentId: $consentId, ')
          ..write('userId: $userId, ')
          ..write('documentId: $documentId, ')
          ..write('action: $action, ')
          ..write('timestamp: $timestamp, ')
          ..write('ipAddress: $ipAddress, ')
          ..write('deviceId: $deviceId, ')
          ..write('deviceInfo: $deviceInfo, ')
          ..write('locationLat: $locationLat, ')
          ..write('locationLon: $locationLon, ')
          ..write('method: $method, ')
          ..write('serverConsentId: $serverConsentId, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('syncAttempts: $syncAttempts, ')
          ..write('lastSyncAttempt: $lastSyncAttempt, ')
          ..write('syncError: $syncError, ')
          ..write('createdAtLocal: $createdAtLocal, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $UserAchievementsTable extends UserAchievements
    with TableInfo<$UserAchievementsTable, UserAchievement> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $UserAchievementsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _achievementIdMeta = const VerificationMeta(
    'achievementId',
  );
  @override
  late final GeneratedColumn<String> achievementId = GeneratedColumn<String>(
    'achievement_id',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 8,
      maxTextLength: 64,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
    'user_id',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 8,
      maxTextLength: 64,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 100,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    true,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 500,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _earnedAtMeta = const VerificationMeta(
    'earnedAt',
  );
  @override
  late final GeneratedColumn<DateTime> earnedAt = GeneratedColumn<DateTime>(
    'earned_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _expiresMeta = const VerificationMeta(
    'expires',
  );
  @override
  late final GeneratedColumn<DateTime> expires = GeneratedColumn<DateTime>(
    'expires',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    achievementId,
    userId,
    name,
    description,
    earnedAt,
    expires,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'user_achievements';
  @override
  VerificationContext validateIntegrity(
    Insertable<UserAchievement> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('achievement_id')) {
      context.handle(
        _achievementIdMeta,
        achievementId.isAcceptableOrUnknown(
          data['achievement_id']!,
          _achievementIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_achievementIdMeta);
    }
    if (data.containsKey('user_id')) {
      context.handle(
        _userIdMeta,
        userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta),
      );
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
      );
    }
    if (data.containsKey('earned_at')) {
      context.handle(
        _earnedAtMeta,
        earnedAt.isAcceptableOrUnknown(data['earned_at']!, _earnedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_earnedAtMeta);
    }
    if (data.containsKey('expires')) {
      context.handle(
        _expiresMeta,
        expires.isAcceptableOrUnknown(data['expires']!, _expiresMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {achievementId};
  @override
  UserAchievement map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return UserAchievement(
      achievementId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}achievement_id'],
      )!,
      userId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      ),
      earnedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}earned_at'],
      )!,
      expires: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}expires'],
      ),
    );
  }

  @override
  $UserAchievementsTable createAlias(String alias) {
    return $UserAchievementsTable(attachedDatabase, alias);
  }
}

class UserAchievement extends DataClass implements Insertable<UserAchievement> {
  final String achievementId;
  final String userId;
  final String name;
  final String? description;
  final DateTime earnedAt;
  final DateTime? expires;
  const UserAchievement({
    required this.achievementId,
    required this.userId,
    required this.name,
    this.description,
    required this.earnedAt,
    this.expires,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['achievement_id'] = Variable<String>(achievementId);
    map['user_id'] = Variable<String>(userId);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || description != null) {
      map['description'] = Variable<String>(description);
    }
    map['earned_at'] = Variable<DateTime>(earnedAt);
    if (!nullToAbsent || expires != null) {
      map['expires'] = Variable<DateTime>(expires);
    }
    return map;
  }

  UserAchievementsCompanion toCompanion(bool nullToAbsent) {
    return UserAchievementsCompanion(
      achievementId: Value(achievementId),
      userId: Value(userId),
      name: Value(name),
      description: description == null && nullToAbsent
          ? const Value.absent()
          : Value(description),
      earnedAt: Value(earnedAt),
      expires: expires == null && nullToAbsent
          ? const Value.absent()
          : Value(expires),
    );
  }

  factory UserAchievement.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return UserAchievement(
      achievementId: serializer.fromJson<String>(json['achievementId']),
      userId: serializer.fromJson<String>(json['userId']),
      name: serializer.fromJson<String>(json['name']),
      description: serializer.fromJson<String?>(json['description']),
      earnedAt: serializer.fromJson<DateTime>(json['earnedAt']),
      expires: serializer.fromJson<DateTime?>(json['expires']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'achievementId': serializer.toJson<String>(achievementId),
      'userId': serializer.toJson<String>(userId),
      'name': serializer.toJson<String>(name),
      'description': serializer.toJson<String?>(description),
      'earnedAt': serializer.toJson<DateTime>(earnedAt),
      'expires': serializer.toJson<DateTime?>(expires),
    };
  }

  UserAchievement copyWith({
    String? achievementId,
    String? userId,
    String? name,
    Value<String?> description = const Value.absent(),
    DateTime? earnedAt,
    Value<DateTime?> expires = const Value.absent(),
  }) => UserAchievement(
    achievementId: achievementId ?? this.achievementId,
    userId: userId ?? this.userId,
    name: name ?? this.name,
    description: description.present ? description.value : this.description,
    earnedAt: earnedAt ?? this.earnedAt,
    expires: expires.present ? expires.value : this.expires,
  );
  UserAchievement copyWithCompanion(UserAchievementsCompanion data) {
    return UserAchievement(
      achievementId: data.achievementId.present
          ? data.achievementId.value
          : this.achievementId,
      userId: data.userId.present ? data.userId.value : this.userId,
      name: data.name.present ? data.name.value : this.name,
      description: data.description.present
          ? data.description.value
          : this.description,
      earnedAt: data.earnedAt.present ? data.earnedAt.value : this.earnedAt,
      expires: data.expires.present ? data.expires.value : this.expires,
    );
  }

  @override
  String toString() {
    return (StringBuffer('UserAchievement(')
          ..write('achievementId: $achievementId, ')
          ..write('userId: $userId, ')
          ..write('name: $name, ')
          ..write('description: $description, ')
          ..write('earnedAt: $earnedAt, ')
          ..write('expires: $expires')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(achievementId, userId, name, description, earnedAt, expires);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is UserAchievement &&
          other.achievementId == this.achievementId &&
          other.userId == this.userId &&
          other.name == this.name &&
          other.description == this.description &&
          other.earnedAt == this.earnedAt &&
          other.expires == this.expires);
}

class UserAchievementsCompanion extends UpdateCompanion<UserAchievement> {
  final Value<String> achievementId;
  final Value<String> userId;
  final Value<String> name;
  final Value<String?> description;
  final Value<DateTime> earnedAt;
  final Value<DateTime?> expires;
  final Value<int> rowid;
  const UserAchievementsCompanion({
    this.achievementId = const Value.absent(),
    this.userId = const Value.absent(),
    this.name = const Value.absent(),
    this.description = const Value.absent(),
    this.earnedAt = const Value.absent(),
    this.expires = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  UserAchievementsCompanion.insert({
    required String achievementId,
    required String userId,
    required String name,
    this.description = const Value.absent(),
    required DateTime earnedAt,
    this.expires = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : achievementId = Value(achievementId),
       userId = Value(userId),
       name = Value(name),
       earnedAt = Value(earnedAt);
  static Insertable<UserAchievement> custom({
    Expression<String>? achievementId,
    Expression<String>? userId,
    Expression<String>? name,
    Expression<String>? description,
    Expression<DateTime>? earnedAt,
    Expression<DateTime>? expires,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (achievementId != null) 'achievement_id': achievementId,
      if (userId != null) 'user_id': userId,
      if (name != null) 'name': name,
      if (description != null) 'description': description,
      if (earnedAt != null) 'earned_at': earnedAt,
      if (expires != null) 'expires': expires,
      if (rowid != null) 'rowid': rowid,
    });
  }

  UserAchievementsCompanion copyWith({
    Value<String>? achievementId,
    Value<String>? userId,
    Value<String>? name,
    Value<String?>? description,
    Value<DateTime>? earnedAt,
    Value<DateTime?>? expires,
    Value<int>? rowid,
  }) {
    return UserAchievementsCompanion(
      achievementId: achievementId ?? this.achievementId,
      userId: userId ?? this.userId,
      name: name ?? this.name,
      description: description ?? this.description,
      earnedAt: earnedAt ?? this.earnedAt,
      expires: expires ?? this.expires,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (achievementId.present) {
      map['achievement_id'] = Variable<String>(achievementId.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (earnedAt.present) {
      map['earned_at'] = Variable<DateTime>(earnedAt.value);
    }
    if (expires.present) {
      map['expires'] = Variable<DateTime>(expires.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('UserAchievementsCompanion(')
          ..write('achievementId: $achievementId, ')
          ..write('userId: $userId, ')
          ..write('name: $name, ')
          ..write('description: $description, ')
          ..write('earnedAt: $earnedAt, ')
          ..write('expires: $expires, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ConsentSessionsTable extends ConsentSessions
    with TableInfo<$ConsentSessionsTable, ConsentSession> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ConsentSessionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _sessionIdMeta = const VerificationMeta(
    'sessionId',
  );
  @override
  late final GeneratedColumn<String> sessionId = GeneratedColumn<String>(
    'session_id',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 8,
      maxTextLength: 64,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
    'user_id',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 8,
      maxTextLength: 64,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _consentModeMeta = const VerificationMeta(
    'consentMode',
  );
  @override
  late final GeneratedColumn<String> consentMode = GeneratedColumn<String>(
    'consent_mode',
    aliasedName,
    false,
    check: () => const CustomExpression(
      "consent_mode IN ('Fast Bystander', 'Complete Consent', 'Healthy Consent')",
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _practiceModeMeta = const VerificationMeta(
    'practiceMode',
  );
  @override
  late final GeneratedColumn<bool> practiceMode = GeneratedColumn<bool>(
    'practice_mode',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("practice_mode" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _initialScoreMeta = const VerificationMeta(
    'initialScore',
  );
  @override
  late final GeneratedColumn<int> initialScore = GeneratedColumn<int>(
    'initial_score',
    aliasedName,
    false,
    check: () =>
        const CustomExpression('initial_score >= 0 AND initial_score <= 200'),
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sessionFinalScoreMeta = const VerificationMeta(
    'sessionFinalScore',
  );
  @override
  late final GeneratedColumn<int> sessionFinalScore = GeneratedColumn<int>(
    'session_final_score',
    aliasedName,
    false,
    check: () => const CustomExpression(
      'session_final_score >= 0 AND session_final_score <= 200',
    ),
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sessionLowMeta = const VerificationMeta(
    'sessionLow',
  );
  @override
  late final GeneratedColumn<int> sessionLow = GeneratedColumn<int>(
    'session_low',
    aliasedName,
    false,
    check: () =>
        const CustomExpression('session_low >= 0 AND session_low <= 200'),
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _userRatedFinalScoreMeta =
      const VerificationMeta('userRatedFinalScore');
  @override
  late final GeneratedColumn<int> userRatedFinalScore = GeneratedColumn<int>(
    'user_rated_final_score',
    aliasedName,
    true,
    check: () => const CustomExpression(
      'user_rated_final_score IS NULL OR (user_rated_final_score >= 0 AND user_rated_final_score <= 200)',
    ),
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _partnerRatedFinalScoreMeta =
      const VerificationMeta('partnerRatedFinalScore');
  @override
  late final GeneratedColumn<int> partnerRatedFinalScore = GeneratedColumn<int>(
    'partner_rated_final_score',
    aliasedName,
    true,
    check: () => const CustomExpression(
      'partner_rated_final_score IS NULL OR (partner_rated_final_score >= 0 AND partner_rated_final_score <= 200)',
    ),
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _timeWeightedScoreMeta = const VerificationMeta(
    'timeWeightedScore',
  );
  @override
  late final GeneratedColumn<double>
  timeWeightedScore = GeneratedColumn<double>(
    'time_weighted_score',
    aliasedName,
    true,
    check: () => const CustomExpression(
      'time_weighted_score IS NULL OR (time_weighted_score >= 0 AND time_weighted_score <= 200)',
    ),
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _condomBreakageCheckMeta =
      const VerificationMeta('condomBreakageCheck');
  @override
  late final GeneratedColumn<String> condomBreakageCheck =
      GeneratedColumn<String>(
        'condom_breakage_check',
        aliasedName,
        true,
        check: () => const CustomExpression(
          "condom_breakage_check IN ('checked', 'not_used')",
        ),
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _startTimeMeta = const VerificationMeta(
    'startTime',
  );
  @override
  late final GeneratedColumn<DateTime> startTime = GeneratedColumn<DateTime>(
    'start_time',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _endTimeMeta = const VerificationMeta(
    'endTime',
  );
  @override
  late final GeneratedColumn<DateTime> endTime = GeneratedColumn<DateTime>(
    'end_time',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _durationMsMeta = const VerificationMeta(
    'durationMs',
  );
  @override
  late final GeneratedColumn<int> durationMs = GeneratedColumn<int>(
    'duration_ms',
    aliasedName,
    false,
    check: () => const CustomExpression('duration_ms >= 0'),
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _locationIdMeta = const VerificationMeta(
    'locationId',
  );
  @override
  late final GeneratedColumn<int> locationId = GeneratedColumn<int>(
    'location_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _currentPartnerIdMeta = const VerificationMeta(
    'currentPartnerId',
  );
  @override
  late final GeneratedColumn<int> currentPartnerId = GeneratedColumn<int>(
    'current_partner_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _partnerVerificationRequiredMeta =
      const VerificationMeta('partnerVerificationRequired');
  @override
  late final GeneratedColumn<bool> partnerVerificationRequired =
      GeneratedColumn<bool>(
        'partner_verification_required',
        aliasedName,
        false,
        type: DriftSqlType.bool,
        requiredDuringInsert: false,
        defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("partner_verification_required" IN (0, 1))',
        ),
        defaultValue: const Constant(false),
      );
  static const VerificationMeta _partnerVerificationStatusMeta =
      const VerificationMeta('partnerVerificationStatus');
  @override
  late final GeneratedColumn<String> partnerVerificationStatus =
      GeneratedColumn<String>(
        'partner_verification_status',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _partnerSpecificSettingsMeta =
      const VerificationMeta('partnerSpecificSettings');
  @override
  late final GeneratedColumn<String> partnerSpecificSettings =
      GeneratedColumn<String>(
        'partner_specific_settings',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _retentionOverrideMeta = const VerificationMeta(
    'retentionOverride',
  );
  @override
  late final GeneratedColumn<String> retentionOverride =
      GeneratedColumn<String>(
        'retention_override',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _scheduledPurgeDateMeta =
      const VerificationMeta('scheduledPurgeDate');
  @override
  late final GeneratedColumn<DateTime> scheduledPurgeDate =
      GeneratedColumn<DateTime>(
        'scheduled_purge_date',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _viewedAtMeta = const VerificationMeta(
    'viewedAt',
  );
  @override
  late final GeneratedColumn<DateTime> viewedAt = GeneratedColumn<DateTime>(
    'viewed_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _afternoonAfterDataMeta =
      const VerificationMeta('afternoonAfterData');
  @override
  late final GeneratedColumn<String> afternoonAfterData =
      GeneratedColumn<String>(
        'afternoon_after_data',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _severityDataMeta = const VerificationMeta(
    'severityData',
  );
  @override
  late final GeneratedColumn<String> severityData = GeneratedColumn<String>(
    'severity_data',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    sessionId,
    userId,
    consentMode,
    practiceMode,
    initialScore,
    sessionFinalScore,
    sessionLow,
    userRatedFinalScore,
    partnerRatedFinalScore,
    timeWeightedScore,
    condomBreakageCheck,
    startTime,
    endTime,
    durationMs,
    locationId,
    notes,
    currentPartnerId,
    partnerVerificationRequired,
    partnerVerificationStatus,
    partnerSpecificSettings,
    retentionOverride,
    scheduledPurgeDate,
    viewedAt,
    afternoonAfterData,
    severityData,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'consent_sessions';
  @override
  VerificationContext validateIntegrity(
    Insertable<ConsentSession> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('session_id')) {
      context.handle(
        _sessionIdMeta,
        sessionId.isAcceptableOrUnknown(data['session_id']!, _sessionIdMeta),
      );
    } else if (isInserting) {
      context.missing(_sessionIdMeta);
    }
    if (data.containsKey('user_id')) {
      context.handle(
        _userIdMeta,
        userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta),
      );
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('consent_mode')) {
      context.handle(
        _consentModeMeta,
        consentMode.isAcceptableOrUnknown(
          data['consent_mode']!,
          _consentModeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_consentModeMeta);
    }
    if (data.containsKey('practice_mode')) {
      context.handle(
        _practiceModeMeta,
        practiceMode.isAcceptableOrUnknown(
          data['practice_mode']!,
          _practiceModeMeta,
        ),
      );
    }
    if (data.containsKey('initial_score')) {
      context.handle(
        _initialScoreMeta,
        initialScore.isAcceptableOrUnknown(
          data['initial_score']!,
          _initialScoreMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_initialScoreMeta);
    }
    if (data.containsKey('session_final_score')) {
      context.handle(
        _sessionFinalScoreMeta,
        sessionFinalScore.isAcceptableOrUnknown(
          data['session_final_score']!,
          _sessionFinalScoreMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_sessionFinalScoreMeta);
    }
    if (data.containsKey('session_low')) {
      context.handle(
        _sessionLowMeta,
        sessionLow.isAcceptableOrUnknown(data['session_low']!, _sessionLowMeta),
      );
    } else if (isInserting) {
      context.missing(_sessionLowMeta);
    }
    if (data.containsKey('user_rated_final_score')) {
      context.handle(
        _userRatedFinalScoreMeta,
        userRatedFinalScore.isAcceptableOrUnknown(
          data['user_rated_final_score']!,
          _userRatedFinalScoreMeta,
        ),
      );
    }
    if (data.containsKey('partner_rated_final_score')) {
      context.handle(
        _partnerRatedFinalScoreMeta,
        partnerRatedFinalScore.isAcceptableOrUnknown(
          data['partner_rated_final_score']!,
          _partnerRatedFinalScoreMeta,
        ),
      );
    }
    if (data.containsKey('time_weighted_score')) {
      context.handle(
        _timeWeightedScoreMeta,
        timeWeightedScore.isAcceptableOrUnknown(
          data['time_weighted_score']!,
          _timeWeightedScoreMeta,
        ),
      );
    }
    if (data.containsKey('condom_breakage_check')) {
      context.handle(
        _condomBreakageCheckMeta,
        condomBreakageCheck.isAcceptableOrUnknown(
          data['condom_breakage_check']!,
          _condomBreakageCheckMeta,
        ),
      );
    }
    if (data.containsKey('start_time')) {
      context.handle(
        _startTimeMeta,
        startTime.isAcceptableOrUnknown(data['start_time']!, _startTimeMeta),
      );
    } else if (isInserting) {
      context.missing(_startTimeMeta);
    }
    if (data.containsKey('end_time')) {
      context.handle(
        _endTimeMeta,
        endTime.isAcceptableOrUnknown(data['end_time']!, _endTimeMeta),
      );
    } else if (isInserting) {
      context.missing(_endTimeMeta);
    }
    if (data.containsKey('duration_ms')) {
      context.handle(
        _durationMsMeta,
        durationMs.isAcceptableOrUnknown(data['duration_ms']!, _durationMsMeta),
      );
    } else if (isInserting) {
      context.missing(_durationMsMeta);
    }
    if (data.containsKey('location_id')) {
      context.handle(
        _locationIdMeta,
        locationId.isAcceptableOrUnknown(data['location_id']!, _locationIdMeta),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('current_partner_id')) {
      context.handle(
        _currentPartnerIdMeta,
        currentPartnerId.isAcceptableOrUnknown(
          data['current_partner_id']!,
          _currentPartnerIdMeta,
        ),
      );
    }
    if (data.containsKey('partner_verification_required')) {
      context.handle(
        _partnerVerificationRequiredMeta,
        partnerVerificationRequired.isAcceptableOrUnknown(
          data['partner_verification_required']!,
          _partnerVerificationRequiredMeta,
        ),
      );
    }
    if (data.containsKey('partner_verification_status')) {
      context.handle(
        _partnerVerificationStatusMeta,
        partnerVerificationStatus.isAcceptableOrUnknown(
          data['partner_verification_status']!,
          _partnerVerificationStatusMeta,
        ),
      );
    }
    if (data.containsKey('partner_specific_settings')) {
      context.handle(
        _partnerSpecificSettingsMeta,
        partnerSpecificSettings.isAcceptableOrUnknown(
          data['partner_specific_settings']!,
          _partnerSpecificSettingsMeta,
        ),
      );
    }
    if (data.containsKey('retention_override')) {
      context.handle(
        _retentionOverrideMeta,
        retentionOverride.isAcceptableOrUnknown(
          data['retention_override']!,
          _retentionOverrideMeta,
        ),
      );
    }
    if (data.containsKey('scheduled_purge_date')) {
      context.handle(
        _scheduledPurgeDateMeta,
        scheduledPurgeDate.isAcceptableOrUnknown(
          data['scheduled_purge_date']!,
          _scheduledPurgeDateMeta,
        ),
      );
    }
    if (data.containsKey('viewed_at')) {
      context.handle(
        _viewedAtMeta,
        viewedAt.isAcceptableOrUnknown(data['viewed_at']!, _viewedAtMeta),
      );
    }
    if (data.containsKey('afternoon_after_data')) {
      context.handle(
        _afternoonAfterDataMeta,
        afternoonAfterData.isAcceptableOrUnknown(
          data['afternoon_after_data']!,
          _afternoonAfterDataMeta,
        ),
      );
    }
    if (data.containsKey('severity_data')) {
      context.handle(
        _severityDataMeta,
        severityData.isAcceptableOrUnknown(
          data['severity_data']!,
          _severityDataMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {sessionId};
  @override
  ConsentSession map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ConsentSession(
      sessionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}session_id'],
      )!,
      userId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_id'],
      )!,
      consentMode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}consent_mode'],
      )!,
      practiceMode: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}practice_mode'],
      )!,
      initialScore: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}initial_score'],
      )!,
      sessionFinalScore: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}session_final_score'],
      )!,
      sessionLow: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}session_low'],
      )!,
      userRatedFinalScore: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}user_rated_final_score'],
      ),
      partnerRatedFinalScore: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}partner_rated_final_score'],
      ),
      timeWeightedScore: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}time_weighted_score'],
      ),
      condomBreakageCheck: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}condom_breakage_check'],
      ),
      startTime: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}start_time'],
      )!,
      endTime: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}end_time'],
      )!,
      durationMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}duration_ms'],
      )!,
      locationId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}location_id'],
      ),
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
      currentPartnerId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}current_partner_id'],
      ),
      partnerVerificationRequired: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}partner_verification_required'],
      )!,
      partnerVerificationStatus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}partner_verification_status'],
      ),
      partnerSpecificSettings: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}partner_specific_settings'],
      ),
      retentionOverride: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}retention_override'],
      ),
      scheduledPurgeDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}scheduled_purge_date'],
      ),
      viewedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}viewed_at'],
      ),
      afternoonAfterData: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}afternoon_after_data'],
      ),
      severityData: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}severity_data'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $ConsentSessionsTable createAlias(String alias) {
    return $ConsentSessionsTable(attachedDatabase, alias);
  }
}

class ConsentSession extends DataClass implements Insertable<ConsentSession> {
  final String sessionId;
  final String userId;
  final String consentMode;
  final bool practiceMode;
  final int initialScore;
  final int sessionFinalScore;
  final int sessionLow;
  final int? userRatedFinalScore;
  final int? partnerRatedFinalScore;
  final double? timeWeightedScore;
  final String? condomBreakageCheck;
  final DateTime startTime;
  final DateTime endTime;
  final int durationMs;
  final int? locationId;
  final String? notes;
  final int? currentPartnerId;
  final bool partnerVerificationRequired;
  final String? partnerVerificationStatus;
  final String? partnerSpecificSettings;
  final String? retentionOverride;
  final DateTime? scheduledPurgeDate;
  final DateTime? viewedAt;
  final String? afternoonAfterData;
  final String? severityData;
  final DateTime createdAt;
  const ConsentSession({
    required this.sessionId,
    required this.userId,
    required this.consentMode,
    required this.practiceMode,
    required this.initialScore,
    required this.sessionFinalScore,
    required this.sessionLow,
    this.userRatedFinalScore,
    this.partnerRatedFinalScore,
    this.timeWeightedScore,
    this.condomBreakageCheck,
    required this.startTime,
    required this.endTime,
    required this.durationMs,
    this.locationId,
    this.notes,
    this.currentPartnerId,
    required this.partnerVerificationRequired,
    this.partnerVerificationStatus,
    this.partnerSpecificSettings,
    this.retentionOverride,
    this.scheduledPurgeDate,
    this.viewedAt,
    this.afternoonAfterData,
    this.severityData,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['session_id'] = Variable<String>(sessionId);
    map['user_id'] = Variable<String>(userId);
    map['consent_mode'] = Variable<String>(consentMode);
    map['practice_mode'] = Variable<bool>(practiceMode);
    map['initial_score'] = Variable<int>(initialScore);
    map['session_final_score'] = Variable<int>(sessionFinalScore);
    map['session_low'] = Variable<int>(sessionLow);
    if (!nullToAbsent || userRatedFinalScore != null) {
      map['user_rated_final_score'] = Variable<int>(userRatedFinalScore);
    }
    if (!nullToAbsent || partnerRatedFinalScore != null) {
      map['partner_rated_final_score'] = Variable<int>(partnerRatedFinalScore);
    }
    if (!nullToAbsent || timeWeightedScore != null) {
      map['time_weighted_score'] = Variable<double>(timeWeightedScore);
    }
    if (!nullToAbsent || condomBreakageCheck != null) {
      map['condom_breakage_check'] = Variable<String>(condomBreakageCheck);
    }
    map['start_time'] = Variable<DateTime>(startTime);
    map['end_time'] = Variable<DateTime>(endTime);
    map['duration_ms'] = Variable<int>(durationMs);
    if (!nullToAbsent || locationId != null) {
      map['location_id'] = Variable<int>(locationId);
    }
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    if (!nullToAbsent || currentPartnerId != null) {
      map['current_partner_id'] = Variable<int>(currentPartnerId);
    }
    map['partner_verification_required'] = Variable<bool>(
      partnerVerificationRequired,
    );
    if (!nullToAbsent || partnerVerificationStatus != null) {
      map['partner_verification_status'] = Variable<String>(
        partnerVerificationStatus,
      );
    }
    if (!nullToAbsent || partnerSpecificSettings != null) {
      map['partner_specific_settings'] = Variable<String>(
        partnerSpecificSettings,
      );
    }
    if (!nullToAbsent || retentionOverride != null) {
      map['retention_override'] = Variable<String>(retentionOverride);
    }
    if (!nullToAbsent || scheduledPurgeDate != null) {
      map['scheduled_purge_date'] = Variable<DateTime>(scheduledPurgeDate);
    }
    if (!nullToAbsent || viewedAt != null) {
      map['viewed_at'] = Variable<DateTime>(viewedAt);
    }
    if (!nullToAbsent || afternoonAfterData != null) {
      map['afternoon_after_data'] = Variable<String>(afternoonAfterData);
    }
    if (!nullToAbsent || severityData != null) {
      map['severity_data'] = Variable<String>(severityData);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  ConsentSessionsCompanion toCompanion(bool nullToAbsent) {
    return ConsentSessionsCompanion(
      sessionId: Value(sessionId),
      userId: Value(userId),
      consentMode: Value(consentMode),
      practiceMode: Value(practiceMode),
      initialScore: Value(initialScore),
      sessionFinalScore: Value(sessionFinalScore),
      sessionLow: Value(sessionLow),
      userRatedFinalScore: userRatedFinalScore == null && nullToAbsent
          ? const Value.absent()
          : Value(userRatedFinalScore),
      partnerRatedFinalScore: partnerRatedFinalScore == null && nullToAbsent
          ? const Value.absent()
          : Value(partnerRatedFinalScore),
      timeWeightedScore: timeWeightedScore == null && nullToAbsent
          ? const Value.absent()
          : Value(timeWeightedScore),
      condomBreakageCheck: condomBreakageCheck == null && nullToAbsent
          ? const Value.absent()
          : Value(condomBreakageCheck),
      startTime: Value(startTime),
      endTime: Value(endTime),
      durationMs: Value(durationMs),
      locationId: locationId == null && nullToAbsent
          ? const Value.absent()
          : Value(locationId),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
      currentPartnerId: currentPartnerId == null && nullToAbsent
          ? const Value.absent()
          : Value(currentPartnerId),
      partnerVerificationRequired: Value(partnerVerificationRequired),
      partnerVerificationStatus:
          partnerVerificationStatus == null && nullToAbsent
          ? const Value.absent()
          : Value(partnerVerificationStatus),
      partnerSpecificSettings: partnerSpecificSettings == null && nullToAbsent
          ? const Value.absent()
          : Value(partnerSpecificSettings),
      retentionOverride: retentionOverride == null && nullToAbsent
          ? const Value.absent()
          : Value(retentionOverride),
      scheduledPurgeDate: scheduledPurgeDate == null && nullToAbsent
          ? const Value.absent()
          : Value(scheduledPurgeDate),
      viewedAt: viewedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(viewedAt),
      afternoonAfterData: afternoonAfterData == null && nullToAbsent
          ? const Value.absent()
          : Value(afternoonAfterData),
      severityData: severityData == null && nullToAbsent
          ? const Value.absent()
          : Value(severityData),
      createdAt: Value(createdAt),
    );
  }

  factory ConsentSession.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ConsentSession(
      sessionId: serializer.fromJson<String>(json['sessionId']),
      userId: serializer.fromJson<String>(json['userId']),
      consentMode: serializer.fromJson<String>(json['consentMode']),
      practiceMode: serializer.fromJson<bool>(json['practiceMode']),
      initialScore: serializer.fromJson<int>(json['initialScore']),
      sessionFinalScore: serializer.fromJson<int>(json['sessionFinalScore']),
      sessionLow: serializer.fromJson<int>(json['sessionLow']),
      userRatedFinalScore: serializer.fromJson<int?>(
        json['userRatedFinalScore'],
      ),
      partnerRatedFinalScore: serializer.fromJson<int?>(
        json['partnerRatedFinalScore'],
      ),
      timeWeightedScore: serializer.fromJson<double?>(
        json['timeWeightedScore'],
      ),
      condomBreakageCheck: serializer.fromJson<String?>(
        json['condomBreakageCheck'],
      ),
      startTime: serializer.fromJson<DateTime>(json['startTime']),
      endTime: serializer.fromJson<DateTime>(json['endTime']),
      durationMs: serializer.fromJson<int>(json['durationMs']),
      locationId: serializer.fromJson<int?>(json['locationId']),
      notes: serializer.fromJson<String?>(json['notes']),
      currentPartnerId: serializer.fromJson<int?>(json['currentPartnerId']),
      partnerVerificationRequired: serializer.fromJson<bool>(
        json['partnerVerificationRequired'],
      ),
      partnerVerificationStatus: serializer.fromJson<String?>(
        json['partnerVerificationStatus'],
      ),
      partnerSpecificSettings: serializer.fromJson<String?>(
        json['partnerSpecificSettings'],
      ),
      retentionOverride: serializer.fromJson<String?>(
        json['retentionOverride'],
      ),
      scheduledPurgeDate: serializer.fromJson<DateTime?>(
        json['scheduledPurgeDate'],
      ),
      viewedAt: serializer.fromJson<DateTime?>(json['viewedAt']),
      afternoonAfterData: serializer.fromJson<String?>(
        json['afternoonAfterData'],
      ),
      severityData: serializer.fromJson<String?>(json['severityData']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'sessionId': serializer.toJson<String>(sessionId),
      'userId': serializer.toJson<String>(userId),
      'consentMode': serializer.toJson<String>(consentMode),
      'practiceMode': serializer.toJson<bool>(practiceMode),
      'initialScore': serializer.toJson<int>(initialScore),
      'sessionFinalScore': serializer.toJson<int>(sessionFinalScore),
      'sessionLow': serializer.toJson<int>(sessionLow),
      'userRatedFinalScore': serializer.toJson<int?>(userRatedFinalScore),
      'partnerRatedFinalScore': serializer.toJson<int?>(partnerRatedFinalScore),
      'timeWeightedScore': serializer.toJson<double?>(timeWeightedScore),
      'condomBreakageCheck': serializer.toJson<String?>(condomBreakageCheck),
      'startTime': serializer.toJson<DateTime>(startTime),
      'endTime': serializer.toJson<DateTime>(endTime),
      'durationMs': serializer.toJson<int>(durationMs),
      'locationId': serializer.toJson<int?>(locationId),
      'notes': serializer.toJson<String?>(notes),
      'currentPartnerId': serializer.toJson<int?>(currentPartnerId),
      'partnerVerificationRequired': serializer.toJson<bool>(
        partnerVerificationRequired,
      ),
      'partnerVerificationStatus': serializer.toJson<String?>(
        partnerVerificationStatus,
      ),
      'partnerSpecificSettings': serializer.toJson<String?>(
        partnerSpecificSettings,
      ),
      'retentionOverride': serializer.toJson<String?>(retentionOverride),
      'scheduledPurgeDate': serializer.toJson<DateTime?>(scheduledPurgeDate),
      'viewedAt': serializer.toJson<DateTime?>(viewedAt),
      'afternoonAfterData': serializer.toJson<String?>(afternoonAfterData),
      'severityData': serializer.toJson<String?>(severityData),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  ConsentSession copyWith({
    String? sessionId,
    String? userId,
    String? consentMode,
    bool? practiceMode,
    int? initialScore,
    int? sessionFinalScore,
    int? sessionLow,
    Value<int?> userRatedFinalScore = const Value.absent(),
    Value<int?> partnerRatedFinalScore = const Value.absent(),
    Value<double?> timeWeightedScore = const Value.absent(),
    Value<String?> condomBreakageCheck = const Value.absent(),
    DateTime? startTime,
    DateTime? endTime,
    int? durationMs,
    Value<int?> locationId = const Value.absent(),
    Value<String?> notes = const Value.absent(),
    Value<int?> currentPartnerId = const Value.absent(),
    bool? partnerVerificationRequired,
    Value<String?> partnerVerificationStatus = const Value.absent(),
    Value<String?> partnerSpecificSettings = const Value.absent(),
    Value<String?> retentionOverride = const Value.absent(),
    Value<DateTime?> scheduledPurgeDate = const Value.absent(),
    Value<DateTime?> viewedAt = const Value.absent(),
    Value<String?> afternoonAfterData = const Value.absent(),
    Value<String?> severityData = const Value.absent(),
    DateTime? createdAt,
  }) => ConsentSession(
    sessionId: sessionId ?? this.sessionId,
    userId: userId ?? this.userId,
    consentMode: consentMode ?? this.consentMode,
    practiceMode: practiceMode ?? this.practiceMode,
    initialScore: initialScore ?? this.initialScore,
    sessionFinalScore: sessionFinalScore ?? this.sessionFinalScore,
    sessionLow: sessionLow ?? this.sessionLow,
    userRatedFinalScore: userRatedFinalScore.present
        ? userRatedFinalScore.value
        : this.userRatedFinalScore,
    partnerRatedFinalScore: partnerRatedFinalScore.present
        ? partnerRatedFinalScore.value
        : this.partnerRatedFinalScore,
    timeWeightedScore: timeWeightedScore.present
        ? timeWeightedScore.value
        : this.timeWeightedScore,
    condomBreakageCheck: condomBreakageCheck.present
        ? condomBreakageCheck.value
        : this.condomBreakageCheck,
    startTime: startTime ?? this.startTime,
    endTime: endTime ?? this.endTime,
    durationMs: durationMs ?? this.durationMs,
    locationId: locationId.present ? locationId.value : this.locationId,
    notes: notes.present ? notes.value : this.notes,
    currentPartnerId: currentPartnerId.present
        ? currentPartnerId.value
        : this.currentPartnerId,
    partnerVerificationRequired:
        partnerVerificationRequired ?? this.partnerVerificationRequired,
    partnerVerificationStatus: partnerVerificationStatus.present
        ? partnerVerificationStatus.value
        : this.partnerVerificationStatus,
    partnerSpecificSettings: partnerSpecificSettings.present
        ? partnerSpecificSettings.value
        : this.partnerSpecificSettings,
    retentionOverride: retentionOverride.present
        ? retentionOverride.value
        : this.retentionOverride,
    scheduledPurgeDate: scheduledPurgeDate.present
        ? scheduledPurgeDate.value
        : this.scheduledPurgeDate,
    viewedAt: viewedAt.present ? viewedAt.value : this.viewedAt,
    afternoonAfterData: afternoonAfterData.present
        ? afternoonAfterData.value
        : this.afternoonAfterData,
    severityData: severityData.present ? severityData.value : this.severityData,
    createdAt: createdAt ?? this.createdAt,
  );
  ConsentSession copyWithCompanion(ConsentSessionsCompanion data) {
    return ConsentSession(
      sessionId: data.sessionId.present ? data.sessionId.value : this.sessionId,
      userId: data.userId.present ? data.userId.value : this.userId,
      consentMode: data.consentMode.present
          ? data.consentMode.value
          : this.consentMode,
      practiceMode: data.practiceMode.present
          ? data.practiceMode.value
          : this.practiceMode,
      initialScore: data.initialScore.present
          ? data.initialScore.value
          : this.initialScore,
      sessionFinalScore: data.sessionFinalScore.present
          ? data.sessionFinalScore.value
          : this.sessionFinalScore,
      sessionLow: data.sessionLow.present
          ? data.sessionLow.value
          : this.sessionLow,
      userRatedFinalScore: data.userRatedFinalScore.present
          ? data.userRatedFinalScore.value
          : this.userRatedFinalScore,
      partnerRatedFinalScore: data.partnerRatedFinalScore.present
          ? data.partnerRatedFinalScore.value
          : this.partnerRatedFinalScore,
      timeWeightedScore: data.timeWeightedScore.present
          ? data.timeWeightedScore.value
          : this.timeWeightedScore,
      condomBreakageCheck: data.condomBreakageCheck.present
          ? data.condomBreakageCheck.value
          : this.condomBreakageCheck,
      startTime: data.startTime.present ? data.startTime.value : this.startTime,
      endTime: data.endTime.present ? data.endTime.value : this.endTime,
      durationMs: data.durationMs.present
          ? data.durationMs.value
          : this.durationMs,
      locationId: data.locationId.present
          ? data.locationId.value
          : this.locationId,
      notes: data.notes.present ? data.notes.value : this.notes,
      currentPartnerId: data.currentPartnerId.present
          ? data.currentPartnerId.value
          : this.currentPartnerId,
      partnerVerificationRequired: data.partnerVerificationRequired.present
          ? data.partnerVerificationRequired.value
          : this.partnerVerificationRequired,
      partnerVerificationStatus: data.partnerVerificationStatus.present
          ? data.partnerVerificationStatus.value
          : this.partnerVerificationStatus,
      partnerSpecificSettings: data.partnerSpecificSettings.present
          ? data.partnerSpecificSettings.value
          : this.partnerSpecificSettings,
      retentionOverride: data.retentionOverride.present
          ? data.retentionOverride.value
          : this.retentionOverride,
      scheduledPurgeDate: data.scheduledPurgeDate.present
          ? data.scheduledPurgeDate.value
          : this.scheduledPurgeDate,
      viewedAt: data.viewedAt.present ? data.viewedAt.value : this.viewedAt,
      afternoonAfterData: data.afternoonAfterData.present
          ? data.afternoonAfterData.value
          : this.afternoonAfterData,
      severityData: data.severityData.present
          ? data.severityData.value
          : this.severityData,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ConsentSession(')
          ..write('sessionId: $sessionId, ')
          ..write('userId: $userId, ')
          ..write('consentMode: $consentMode, ')
          ..write('practiceMode: $practiceMode, ')
          ..write('initialScore: $initialScore, ')
          ..write('sessionFinalScore: $sessionFinalScore, ')
          ..write('sessionLow: $sessionLow, ')
          ..write('userRatedFinalScore: $userRatedFinalScore, ')
          ..write('partnerRatedFinalScore: $partnerRatedFinalScore, ')
          ..write('timeWeightedScore: $timeWeightedScore, ')
          ..write('condomBreakageCheck: $condomBreakageCheck, ')
          ..write('startTime: $startTime, ')
          ..write('endTime: $endTime, ')
          ..write('durationMs: $durationMs, ')
          ..write('locationId: $locationId, ')
          ..write('notes: $notes, ')
          ..write('currentPartnerId: $currentPartnerId, ')
          ..write('partnerVerificationRequired: $partnerVerificationRequired, ')
          ..write('partnerVerificationStatus: $partnerVerificationStatus, ')
          ..write('partnerSpecificSettings: $partnerSpecificSettings, ')
          ..write('retentionOverride: $retentionOverride, ')
          ..write('scheduledPurgeDate: $scheduledPurgeDate, ')
          ..write('viewedAt: $viewedAt, ')
          ..write('afternoonAfterData: $afternoonAfterData, ')
          ..write('severityData: $severityData, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    sessionId,
    userId,
    consentMode,
    practiceMode,
    initialScore,
    sessionFinalScore,
    sessionLow,
    userRatedFinalScore,
    partnerRatedFinalScore,
    timeWeightedScore,
    condomBreakageCheck,
    startTime,
    endTime,
    durationMs,
    locationId,
    notes,
    currentPartnerId,
    partnerVerificationRequired,
    partnerVerificationStatus,
    partnerSpecificSettings,
    retentionOverride,
    scheduledPurgeDate,
    viewedAt,
    afternoonAfterData,
    severityData,
    createdAt,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ConsentSession &&
          other.sessionId == this.sessionId &&
          other.userId == this.userId &&
          other.consentMode == this.consentMode &&
          other.practiceMode == this.practiceMode &&
          other.initialScore == this.initialScore &&
          other.sessionFinalScore == this.sessionFinalScore &&
          other.sessionLow == this.sessionLow &&
          other.userRatedFinalScore == this.userRatedFinalScore &&
          other.partnerRatedFinalScore == this.partnerRatedFinalScore &&
          other.timeWeightedScore == this.timeWeightedScore &&
          other.condomBreakageCheck == this.condomBreakageCheck &&
          other.startTime == this.startTime &&
          other.endTime == this.endTime &&
          other.durationMs == this.durationMs &&
          other.locationId == this.locationId &&
          other.notes == this.notes &&
          other.currentPartnerId == this.currentPartnerId &&
          other.partnerVerificationRequired ==
              this.partnerVerificationRequired &&
          other.partnerVerificationStatus == this.partnerVerificationStatus &&
          other.partnerSpecificSettings == this.partnerSpecificSettings &&
          other.retentionOverride == this.retentionOverride &&
          other.scheduledPurgeDate == this.scheduledPurgeDate &&
          other.viewedAt == this.viewedAt &&
          other.afternoonAfterData == this.afternoonAfterData &&
          other.severityData == this.severityData &&
          other.createdAt == this.createdAt);
}

class ConsentSessionsCompanion extends UpdateCompanion<ConsentSession> {
  final Value<String> sessionId;
  final Value<String> userId;
  final Value<String> consentMode;
  final Value<bool> practiceMode;
  final Value<int> initialScore;
  final Value<int> sessionFinalScore;
  final Value<int> sessionLow;
  final Value<int?> userRatedFinalScore;
  final Value<int?> partnerRatedFinalScore;
  final Value<double?> timeWeightedScore;
  final Value<String?> condomBreakageCheck;
  final Value<DateTime> startTime;
  final Value<DateTime> endTime;
  final Value<int> durationMs;
  final Value<int?> locationId;
  final Value<String?> notes;
  final Value<int?> currentPartnerId;
  final Value<bool> partnerVerificationRequired;
  final Value<String?> partnerVerificationStatus;
  final Value<String?> partnerSpecificSettings;
  final Value<String?> retentionOverride;
  final Value<DateTime?> scheduledPurgeDate;
  final Value<DateTime?> viewedAt;
  final Value<String?> afternoonAfterData;
  final Value<String?> severityData;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const ConsentSessionsCompanion({
    this.sessionId = const Value.absent(),
    this.userId = const Value.absent(),
    this.consentMode = const Value.absent(),
    this.practiceMode = const Value.absent(),
    this.initialScore = const Value.absent(),
    this.sessionFinalScore = const Value.absent(),
    this.sessionLow = const Value.absent(),
    this.userRatedFinalScore = const Value.absent(),
    this.partnerRatedFinalScore = const Value.absent(),
    this.timeWeightedScore = const Value.absent(),
    this.condomBreakageCheck = const Value.absent(),
    this.startTime = const Value.absent(),
    this.endTime = const Value.absent(),
    this.durationMs = const Value.absent(),
    this.locationId = const Value.absent(),
    this.notes = const Value.absent(),
    this.currentPartnerId = const Value.absent(),
    this.partnerVerificationRequired = const Value.absent(),
    this.partnerVerificationStatus = const Value.absent(),
    this.partnerSpecificSettings = const Value.absent(),
    this.retentionOverride = const Value.absent(),
    this.scheduledPurgeDate = const Value.absent(),
    this.viewedAt = const Value.absent(),
    this.afternoonAfterData = const Value.absent(),
    this.severityData = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ConsentSessionsCompanion.insert({
    required String sessionId,
    required String userId,
    required String consentMode,
    this.practiceMode = const Value.absent(),
    required int initialScore,
    required int sessionFinalScore,
    required int sessionLow,
    this.userRatedFinalScore = const Value.absent(),
    this.partnerRatedFinalScore = const Value.absent(),
    this.timeWeightedScore = const Value.absent(),
    this.condomBreakageCheck = const Value.absent(),
    required DateTime startTime,
    required DateTime endTime,
    required int durationMs,
    this.locationId = const Value.absent(),
    this.notes = const Value.absent(),
    this.currentPartnerId = const Value.absent(),
    this.partnerVerificationRequired = const Value.absent(),
    this.partnerVerificationStatus = const Value.absent(),
    this.partnerSpecificSettings = const Value.absent(),
    this.retentionOverride = const Value.absent(),
    this.scheduledPurgeDate = const Value.absent(),
    this.viewedAt = const Value.absent(),
    this.afternoonAfterData = const Value.absent(),
    this.severityData = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : sessionId = Value(sessionId),
       userId = Value(userId),
       consentMode = Value(consentMode),
       initialScore = Value(initialScore),
       sessionFinalScore = Value(sessionFinalScore),
       sessionLow = Value(sessionLow),
       startTime = Value(startTime),
       endTime = Value(endTime),
       durationMs = Value(durationMs);
  static Insertable<ConsentSession> custom({
    Expression<String>? sessionId,
    Expression<String>? userId,
    Expression<String>? consentMode,
    Expression<bool>? practiceMode,
    Expression<int>? initialScore,
    Expression<int>? sessionFinalScore,
    Expression<int>? sessionLow,
    Expression<int>? userRatedFinalScore,
    Expression<int>? partnerRatedFinalScore,
    Expression<double>? timeWeightedScore,
    Expression<String>? condomBreakageCheck,
    Expression<DateTime>? startTime,
    Expression<DateTime>? endTime,
    Expression<int>? durationMs,
    Expression<int>? locationId,
    Expression<String>? notes,
    Expression<int>? currentPartnerId,
    Expression<bool>? partnerVerificationRequired,
    Expression<String>? partnerVerificationStatus,
    Expression<String>? partnerSpecificSettings,
    Expression<String>? retentionOverride,
    Expression<DateTime>? scheduledPurgeDate,
    Expression<DateTime>? viewedAt,
    Expression<String>? afternoonAfterData,
    Expression<String>? severityData,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (sessionId != null) 'session_id': sessionId,
      if (userId != null) 'user_id': userId,
      if (consentMode != null) 'consent_mode': consentMode,
      if (practiceMode != null) 'practice_mode': practiceMode,
      if (initialScore != null) 'initial_score': initialScore,
      if (sessionFinalScore != null) 'session_final_score': sessionFinalScore,
      if (sessionLow != null) 'session_low': sessionLow,
      if (userRatedFinalScore != null)
        'user_rated_final_score': userRatedFinalScore,
      if (partnerRatedFinalScore != null)
        'partner_rated_final_score': partnerRatedFinalScore,
      if (timeWeightedScore != null) 'time_weighted_score': timeWeightedScore,
      if (condomBreakageCheck != null)
        'condom_breakage_check': condomBreakageCheck,
      if (startTime != null) 'start_time': startTime,
      if (endTime != null) 'end_time': endTime,
      if (durationMs != null) 'duration_ms': durationMs,
      if (locationId != null) 'location_id': locationId,
      if (notes != null) 'notes': notes,
      if (currentPartnerId != null) 'current_partner_id': currentPartnerId,
      if (partnerVerificationRequired != null)
        'partner_verification_required': partnerVerificationRequired,
      if (partnerVerificationStatus != null)
        'partner_verification_status': partnerVerificationStatus,
      if (partnerSpecificSettings != null)
        'partner_specific_settings': partnerSpecificSettings,
      if (retentionOverride != null) 'retention_override': retentionOverride,
      if (scheduledPurgeDate != null)
        'scheduled_purge_date': scheduledPurgeDate,
      if (viewedAt != null) 'viewed_at': viewedAt,
      if (afternoonAfterData != null)
        'afternoon_after_data': afternoonAfterData,
      if (severityData != null) 'severity_data': severityData,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ConsentSessionsCompanion copyWith({
    Value<String>? sessionId,
    Value<String>? userId,
    Value<String>? consentMode,
    Value<bool>? practiceMode,
    Value<int>? initialScore,
    Value<int>? sessionFinalScore,
    Value<int>? sessionLow,
    Value<int?>? userRatedFinalScore,
    Value<int?>? partnerRatedFinalScore,
    Value<double?>? timeWeightedScore,
    Value<String?>? condomBreakageCheck,
    Value<DateTime>? startTime,
    Value<DateTime>? endTime,
    Value<int>? durationMs,
    Value<int?>? locationId,
    Value<String?>? notes,
    Value<int?>? currentPartnerId,
    Value<bool>? partnerVerificationRequired,
    Value<String?>? partnerVerificationStatus,
    Value<String?>? partnerSpecificSettings,
    Value<String?>? retentionOverride,
    Value<DateTime?>? scheduledPurgeDate,
    Value<DateTime?>? viewedAt,
    Value<String?>? afternoonAfterData,
    Value<String?>? severityData,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return ConsentSessionsCompanion(
      sessionId: sessionId ?? this.sessionId,
      userId: userId ?? this.userId,
      consentMode: consentMode ?? this.consentMode,
      practiceMode: practiceMode ?? this.practiceMode,
      initialScore: initialScore ?? this.initialScore,
      sessionFinalScore: sessionFinalScore ?? this.sessionFinalScore,
      sessionLow: sessionLow ?? this.sessionLow,
      userRatedFinalScore: userRatedFinalScore ?? this.userRatedFinalScore,
      partnerRatedFinalScore:
          partnerRatedFinalScore ?? this.partnerRatedFinalScore,
      timeWeightedScore: timeWeightedScore ?? this.timeWeightedScore,
      condomBreakageCheck: condomBreakageCheck ?? this.condomBreakageCheck,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      durationMs: durationMs ?? this.durationMs,
      locationId: locationId ?? this.locationId,
      notes: notes ?? this.notes,
      currentPartnerId: currentPartnerId ?? this.currentPartnerId,
      partnerVerificationRequired:
          partnerVerificationRequired ?? this.partnerVerificationRequired,
      partnerVerificationStatus:
          partnerVerificationStatus ?? this.partnerVerificationStatus,
      partnerSpecificSettings:
          partnerSpecificSettings ?? this.partnerSpecificSettings,
      retentionOverride: retentionOverride ?? this.retentionOverride,
      scheduledPurgeDate: scheduledPurgeDate ?? this.scheduledPurgeDate,
      viewedAt: viewedAt ?? this.viewedAt,
      afternoonAfterData: afternoonAfterData ?? this.afternoonAfterData,
      severityData: severityData ?? this.severityData,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (sessionId.present) {
      map['session_id'] = Variable<String>(sessionId.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (consentMode.present) {
      map['consent_mode'] = Variable<String>(consentMode.value);
    }
    if (practiceMode.present) {
      map['practice_mode'] = Variable<bool>(practiceMode.value);
    }
    if (initialScore.present) {
      map['initial_score'] = Variable<int>(initialScore.value);
    }
    if (sessionFinalScore.present) {
      map['session_final_score'] = Variable<int>(sessionFinalScore.value);
    }
    if (sessionLow.present) {
      map['session_low'] = Variable<int>(sessionLow.value);
    }
    if (userRatedFinalScore.present) {
      map['user_rated_final_score'] = Variable<int>(userRatedFinalScore.value);
    }
    if (partnerRatedFinalScore.present) {
      map['partner_rated_final_score'] = Variable<int>(
        partnerRatedFinalScore.value,
      );
    }
    if (timeWeightedScore.present) {
      map['time_weighted_score'] = Variable<double>(timeWeightedScore.value);
    }
    if (condomBreakageCheck.present) {
      map['condom_breakage_check'] = Variable<String>(
        condomBreakageCheck.value,
      );
    }
    if (startTime.present) {
      map['start_time'] = Variable<DateTime>(startTime.value);
    }
    if (endTime.present) {
      map['end_time'] = Variable<DateTime>(endTime.value);
    }
    if (durationMs.present) {
      map['duration_ms'] = Variable<int>(durationMs.value);
    }
    if (locationId.present) {
      map['location_id'] = Variable<int>(locationId.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (currentPartnerId.present) {
      map['current_partner_id'] = Variable<int>(currentPartnerId.value);
    }
    if (partnerVerificationRequired.present) {
      map['partner_verification_required'] = Variable<bool>(
        partnerVerificationRequired.value,
      );
    }
    if (partnerVerificationStatus.present) {
      map['partner_verification_status'] = Variable<String>(
        partnerVerificationStatus.value,
      );
    }
    if (partnerSpecificSettings.present) {
      map['partner_specific_settings'] = Variable<String>(
        partnerSpecificSettings.value,
      );
    }
    if (retentionOverride.present) {
      map['retention_override'] = Variable<String>(retentionOverride.value);
    }
    if (scheduledPurgeDate.present) {
      map['scheduled_purge_date'] = Variable<DateTime>(
        scheduledPurgeDate.value,
      );
    }
    if (viewedAt.present) {
      map['viewed_at'] = Variable<DateTime>(viewedAt.value);
    }
    if (afternoonAfterData.present) {
      map['afternoon_after_data'] = Variable<String>(afternoonAfterData.value);
    }
    if (severityData.present) {
      map['severity_data'] = Variable<String>(severityData.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ConsentSessionsCompanion(')
          ..write('sessionId: $sessionId, ')
          ..write('userId: $userId, ')
          ..write('consentMode: $consentMode, ')
          ..write('practiceMode: $practiceMode, ')
          ..write('initialScore: $initialScore, ')
          ..write('sessionFinalScore: $sessionFinalScore, ')
          ..write('sessionLow: $sessionLow, ')
          ..write('userRatedFinalScore: $userRatedFinalScore, ')
          ..write('partnerRatedFinalScore: $partnerRatedFinalScore, ')
          ..write('timeWeightedScore: $timeWeightedScore, ')
          ..write('condomBreakageCheck: $condomBreakageCheck, ')
          ..write('startTime: $startTime, ')
          ..write('endTime: $endTime, ')
          ..write('durationMs: $durationMs, ')
          ..write('locationId: $locationId, ')
          ..write('notes: $notes, ')
          ..write('currentPartnerId: $currentPartnerId, ')
          ..write('partnerVerificationRequired: $partnerVerificationRequired, ')
          ..write('partnerVerificationStatus: $partnerVerificationStatus, ')
          ..write('partnerSpecificSettings: $partnerSpecificSettings, ')
          ..write('retentionOverride: $retentionOverride, ')
          ..write('scheduledPurgeDate: $scheduledPurgeDate, ')
          ..write('viewedAt: $viewedAt, ')
          ..write('afternoonAfterData: $afternoonAfterData, ')
          ..write('severityData: $severityData, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SafewordEventsTable extends SafewordEvents
    with TableInfo<$SafewordEventsTable, SafewordEventRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SafewordEventsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _eventIdMeta = const VerificationMeta(
    'eventId',
  );
  @override
  late final GeneratedColumn<int> eventId = GeneratedColumn<int>(
    'event_id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _sessionIdMeta = const VerificationMeta(
    'sessionId',
  );
  @override
  late final GeneratedColumn<String> sessionId = GeneratedColumn<String>(
    'session_id',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 8,
      maxTextLength: 64,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _safewordMeta = const VerificationMeta(
    'safeword',
  );
  @override
  late final GeneratedColumn<String> safeword = GeneratedColumn<String>(
    'safeword',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 100,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _timestampMeta = const VerificationMeta(
    'timestamp',
  );
  @override
  late final GeneratedColumn<DateTime> timestamp = GeneratedColumn<DateTime>(
    'timestamp',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _timepointMsMeta = const VerificationMeta(
    'timepointMs',
  );
  @override
  late final GeneratedColumn<int> timepointMs = GeneratedColumn<int>(
    'timepoint_ms',
    aliasedName,
    false,
    check: () => const CustomExpression('timepoint_ms >= 0'),
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _scoreBeforeMeta = const VerificationMeta(
    'scoreBefore',
  );
  @override
  late final GeneratedColumn<int> scoreBefore = GeneratedColumn<int>(
    'score_before',
    aliasedName,
    false,
    check: () =>
        const CustomExpression('score_before >= 0 AND score_before <= 200'),
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _scoreAfterMeta = const VerificationMeta(
    'scoreAfter',
  );
  @override
  late final GeneratedColumn<int> scoreAfter = GeneratedColumn<int>(
    'score_after',
    aliasedName,
    false,
    check: () =>
        const CustomExpression('score_after >= 0 AND score_after <= 200'),
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _safewordTypeMeta = const VerificationMeta(
    'safewordType',
  );
  @override
  late final GeneratedColumn<String> safewordType = GeneratedColumn<String>(
    'safeword_type',
    aliasedName,
    true,
    check: () => const CustomExpression(
      "safeword_type IN ('positive', 'yellow', 'red') OR safeword_type IS NULL",
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    eventId,
    sessionId,
    safeword,
    timestamp,
    timepointMs,
    scoreBefore,
    scoreAfter,
    safewordType,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'safeword_events';
  @override
  VerificationContext validateIntegrity(
    Insertable<SafewordEventRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('event_id')) {
      context.handle(
        _eventIdMeta,
        eventId.isAcceptableOrUnknown(data['event_id']!, _eventIdMeta),
      );
    }
    if (data.containsKey('session_id')) {
      context.handle(
        _sessionIdMeta,
        sessionId.isAcceptableOrUnknown(data['session_id']!, _sessionIdMeta),
      );
    } else if (isInserting) {
      context.missing(_sessionIdMeta);
    }
    if (data.containsKey('safeword')) {
      context.handle(
        _safewordMeta,
        safeword.isAcceptableOrUnknown(data['safeword']!, _safewordMeta),
      );
    } else if (isInserting) {
      context.missing(_safewordMeta);
    }
    if (data.containsKey('timestamp')) {
      context.handle(
        _timestampMeta,
        timestamp.isAcceptableOrUnknown(data['timestamp']!, _timestampMeta),
      );
    } else if (isInserting) {
      context.missing(_timestampMeta);
    }
    if (data.containsKey('timepoint_ms')) {
      context.handle(
        _timepointMsMeta,
        timepointMs.isAcceptableOrUnknown(
          data['timepoint_ms']!,
          _timepointMsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_timepointMsMeta);
    }
    if (data.containsKey('score_before')) {
      context.handle(
        _scoreBeforeMeta,
        scoreBefore.isAcceptableOrUnknown(
          data['score_before']!,
          _scoreBeforeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_scoreBeforeMeta);
    }
    if (data.containsKey('score_after')) {
      context.handle(
        _scoreAfterMeta,
        scoreAfter.isAcceptableOrUnknown(data['score_after']!, _scoreAfterMeta),
      );
    } else if (isInserting) {
      context.missing(_scoreAfterMeta);
    }
    if (data.containsKey('safeword_type')) {
      context.handle(
        _safewordTypeMeta,
        safewordType.isAcceptableOrUnknown(
          data['safeword_type']!,
          _safewordTypeMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {eventId};
  @override
  SafewordEventRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SafewordEventRecord(
      eventId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}event_id'],
      )!,
      sessionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}session_id'],
      )!,
      safeword: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}safeword'],
      )!,
      timestamp: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}timestamp'],
      )!,
      timepointMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}timepoint_ms'],
      )!,
      scoreBefore: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}score_before'],
      )!,
      scoreAfter: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}score_after'],
      )!,
      safewordType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}safeword_type'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $SafewordEventsTable createAlias(String alias) {
    return $SafewordEventsTable(attachedDatabase, alias);
  }
}

class SafewordEventRecord extends DataClass
    implements Insertable<SafewordEventRecord> {
  final int eventId;
  final String sessionId;
  final String safeword;
  final DateTime timestamp;
  final int timepointMs;
  final int scoreBefore;
  final int scoreAfter;
  final String? safewordType;
  final DateTime createdAt;
  const SafewordEventRecord({
    required this.eventId,
    required this.sessionId,
    required this.safeword,
    required this.timestamp,
    required this.timepointMs,
    required this.scoreBefore,
    required this.scoreAfter,
    this.safewordType,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['event_id'] = Variable<int>(eventId);
    map['session_id'] = Variable<String>(sessionId);
    map['safeword'] = Variable<String>(safeword);
    map['timestamp'] = Variable<DateTime>(timestamp);
    map['timepoint_ms'] = Variable<int>(timepointMs);
    map['score_before'] = Variable<int>(scoreBefore);
    map['score_after'] = Variable<int>(scoreAfter);
    if (!nullToAbsent || safewordType != null) {
      map['safeword_type'] = Variable<String>(safewordType);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  SafewordEventsCompanion toCompanion(bool nullToAbsent) {
    return SafewordEventsCompanion(
      eventId: Value(eventId),
      sessionId: Value(sessionId),
      safeword: Value(safeword),
      timestamp: Value(timestamp),
      timepointMs: Value(timepointMs),
      scoreBefore: Value(scoreBefore),
      scoreAfter: Value(scoreAfter),
      safewordType: safewordType == null && nullToAbsent
          ? const Value.absent()
          : Value(safewordType),
      createdAt: Value(createdAt),
    );
  }

  factory SafewordEventRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SafewordEventRecord(
      eventId: serializer.fromJson<int>(json['eventId']),
      sessionId: serializer.fromJson<String>(json['sessionId']),
      safeword: serializer.fromJson<String>(json['safeword']),
      timestamp: serializer.fromJson<DateTime>(json['timestamp']),
      timepointMs: serializer.fromJson<int>(json['timepointMs']),
      scoreBefore: serializer.fromJson<int>(json['scoreBefore']),
      scoreAfter: serializer.fromJson<int>(json['scoreAfter']),
      safewordType: serializer.fromJson<String?>(json['safewordType']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'eventId': serializer.toJson<int>(eventId),
      'sessionId': serializer.toJson<String>(sessionId),
      'safeword': serializer.toJson<String>(safeword),
      'timestamp': serializer.toJson<DateTime>(timestamp),
      'timepointMs': serializer.toJson<int>(timepointMs),
      'scoreBefore': serializer.toJson<int>(scoreBefore),
      'scoreAfter': serializer.toJson<int>(scoreAfter),
      'safewordType': serializer.toJson<String?>(safewordType),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  SafewordEventRecord copyWith({
    int? eventId,
    String? sessionId,
    String? safeword,
    DateTime? timestamp,
    int? timepointMs,
    int? scoreBefore,
    int? scoreAfter,
    Value<String?> safewordType = const Value.absent(),
    DateTime? createdAt,
  }) => SafewordEventRecord(
    eventId: eventId ?? this.eventId,
    sessionId: sessionId ?? this.sessionId,
    safeword: safeword ?? this.safeword,
    timestamp: timestamp ?? this.timestamp,
    timepointMs: timepointMs ?? this.timepointMs,
    scoreBefore: scoreBefore ?? this.scoreBefore,
    scoreAfter: scoreAfter ?? this.scoreAfter,
    safewordType: safewordType.present ? safewordType.value : this.safewordType,
    createdAt: createdAt ?? this.createdAt,
  );
  SafewordEventRecord copyWithCompanion(SafewordEventsCompanion data) {
    return SafewordEventRecord(
      eventId: data.eventId.present ? data.eventId.value : this.eventId,
      sessionId: data.sessionId.present ? data.sessionId.value : this.sessionId,
      safeword: data.safeword.present ? data.safeword.value : this.safeword,
      timestamp: data.timestamp.present ? data.timestamp.value : this.timestamp,
      timepointMs: data.timepointMs.present
          ? data.timepointMs.value
          : this.timepointMs,
      scoreBefore: data.scoreBefore.present
          ? data.scoreBefore.value
          : this.scoreBefore,
      scoreAfter: data.scoreAfter.present
          ? data.scoreAfter.value
          : this.scoreAfter,
      safewordType: data.safewordType.present
          ? data.safewordType.value
          : this.safewordType,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SafewordEventRecord(')
          ..write('eventId: $eventId, ')
          ..write('sessionId: $sessionId, ')
          ..write('safeword: $safeword, ')
          ..write('timestamp: $timestamp, ')
          ..write('timepointMs: $timepointMs, ')
          ..write('scoreBefore: $scoreBefore, ')
          ..write('scoreAfter: $scoreAfter, ')
          ..write('safewordType: $safewordType, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    eventId,
    sessionId,
    safeword,
    timestamp,
    timepointMs,
    scoreBefore,
    scoreAfter,
    safewordType,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SafewordEventRecord &&
          other.eventId == this.eventId &&
          other.sessionId == this.sessionId &&
          other.safeword == this.safeword &&
          other.timestamp == this.timestamp &&
          other.timepointMs == this.timepointMs &&
          other.scoreBefore == this.scoreBefore &&
          other.scoreAfter == this.scoreAfter &&
          other.safewordType == this.safewordType &&
          other.createdAt == this.createdAt);
}

class SafewordEventsCompanion extends UpdateCompanion<SafewordEventRecord> {
  final Value<int> eventId;
  final Value<String> sessionId;
  final Value<String> safeword;
  final Value<DateTime> timestamp;
  final Value<int> timepointMs;
  final Value<int> scoreBefore;
  final Value<int> scoreAfter;
  final Value<String?> safewordType;
  final Value<DateTime> createdAt;
  const SafewordEventsCompanion({
    this.eventId = const Value.absent(),
    this.sessionId = const Value.absent(),
    this.safeword = const Value.absent(),
    this.timestamp = const Value.absent(),
    this.timepointMs = const Value.absent(),
    this.scoreBefore = const Value.absent(),
    this.scoreAfter = const Value.absent(),
    this.safewordType = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  SafewordEventsCompanion.insert({
    this.eventId = const Value.absent(),
    required String sessionId,
    required String safeword,
    required DateTime timestamp,
    required int timepointMs,
    required int scoreBefore,
    required int scoreAfter,
    this.safewordType = const Value.absent(),
    this.createdAt = const Value.absent(),
  }) : sessionId = Value(sessionId),
       safeword = Value(safeword),
       timestamp = Value(timestamp),
       timepointMs = Value(timepointMs),
       scoreBefore = Value(scoreBefore),
       scoreAfter = Value(scoreAfter);
  static Insertable<SafewordEventRecord> custom({
    Expression<int>? eventId,
    Expression<String>? sessionId,
    Expression<String>? safeword,
    Expression<DateTime>? timestamp,
    Expression<int>? timepointMs,
    Expression<int>? scoreBefore,
    Expression<int>? scoreAfter,
    Expression<String>? safewordType,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (eventId != null) 'event_id': eventId,
      if (sessionId != null) 'session_id': sessionId,
      if (safeword != null) 'safeword': safeword,
      if (timestamp != null) 'timestamp': timestamp,
      if (timepointMs != null) 'timepoint_ms': timepointMs,
      if (scoreBefore != null) 'score_before': scoreBefore,
      if (scoreAfter != null) 'score_after': scoreAfter,
      if (safewordType != null) 'safeword_type': safewordType,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  SafewordEventsCompanion copyWith({
    Value<int>? eventId,
    Value<String>? sessionId,
    Value<String>? safeword,
    Value<DateTime>? timestamp,
    Value<int>? timepointMs,
    Value<int>? scoreBefore,
    Value<int>? scoreAfter,
    Value<String?>? safewordType,
    Value<DateTime>? createdAt,
  }) {
    return SafewordEventsCompanion(
      eventId: eventId ?? this.eventId,
      sessionId: sessionId ?? this.sessionId,
      safeword: safeword ?? this.safeword,
      timestamp: timestamp ?? this.timestamp,
      timepointMs: timepointMs ?? this.timepointMs,
      scoreBefore: scoreBefore ?? this.scoreBefore,
      scoreAfter: scoreAfter ?? this.scoreAfter,
      safewordType: safewordType ?? this.safewordType,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (eventId.present) {
      map['event_id'] = Variable<int>(eventId.value);
    }
    if (sessionId.present) {
      map['session_id'] = Variable<String>(sessionId.value);
    }
    if (safeword.present) {
      map['safeword'] = Variable<String>(safeword.value);
    }
    if (timestamp.present) {
      map['timestamp'] = Variable<DateTime>(timestamp.value);
    }
    if (timepointMs.present) {
      map['timepoint_ms'] = Variable<int>(timepointMs.value);
    }
    if (scoreBefore.present) {
      map['score_before'] = Variable<int>(scoreBefore.value);
    }
    if (scoreAfter.present) {
      map['score_after'] = Variable<int>(scoreAfter.value);
    }
    if (safewordType.present) {
      map['safeword_type'] = Variable<String>(safewordType.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SafewordEventsCompanion(')
          ..write('eventId: $eventId, ')
          ..write('sessionId: $sessionId, ')
          ..write('safeword: $safeword, ')
          ..write('timestamp: $timestamp, ')
          ..write('timepointMs: $timepointMs, ')
          ..write('scoreBefore: $scoreBefore, ')
          ..write('scoreAfter: $scoreAfter, ')
          ..write('safewordType: $safewordType, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $ConflictRecordingsTable extends ConflictRecordings
    with TableInfo<$ConflictRecordingsTable, ConflictRecording> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ConflictRecordingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _recordingIdMeta = const VerificationMeta(
    'recordingId',
  );
  @override
  late final GeneratedColumn<int> recordingId = GeneratedColumn<int>(
    'recording_id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _sessionIdMeta = const VerificationMeta(
    'sessionId',
  );
  @override
  late final GeneratedColumn<String> sessionId = GeneratedColumn<String>(
    'session_id',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 8,
      maxTextLength: 64,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _filePathMeta = const VerificationMeta(
    'filePath',
  );
  @override
  late final GeneratedColumn<String> filePath = GeneratedColumn<String>(
    'file_path',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _displayNameMeta = const VerificationMeta(
    'displayName',
  );
  @override
  late final GeneratedColumn<String> displayName = GeneratedColumn<String>(
    'display_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('Conflict Recording'),
  );
  static const VerificationMeta _recordingStartMeta = const VerificationMeta(
    'recordingStart',
  );
  @override
  late final GeneratedColumn<DateTime> recordingStart =
      GeneratedColumn<DateTime>(
        'recording_start',
        aliasedName,
        false,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _recordingEndMeta = const VerificationMeta(
    'recordingEnd',
  );
  @override
  late final GeneratedColumn<DateTime> recordingEnd = GeneratedColumn<DateTime>(
    'recording_end',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _fileSizeBytesMeta = const VerificationMeta(
    'fileSizeBytes',
  );
  @override
  late final GeneratedColumn<int> fileSizeBytes = GeneratedColumn<int>(
    'file_size_bytes',
    aliasedName,
    true,
    check: () => const CustomExpression('file_size_bytes >= 0'),
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    recordingId,
    sessionId,
    filePath,
    displayName,
    recordingStart,
    recordingEnd,
    fileSizeBytes,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'conflict_recordings';
  @override
  VerificationContext validateIntegrity(
    Insertable<ConflictRecording> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('recording_id')) {
      context.handle(
        _recordingIdMeta,
        recordingId.isAcceptableOrUnknown(
          data['recording_id']!,
          _recordingIdMeta,
        ),
      );
    }
    if (data.containsKey('session_id')) {
      context.handle(
        _sessionIdMeta,
        sessionId.isAcceptableOrUnknown(data['session_id']!, _sessionIdMeta),
      );
    } else if (isInserting) {
      context.missing(_sessionIdMeta);
    }
    if (data.containsKey('file_path')) {
      context.handle(
        _filePathMeta,
        filePath.isAcceptableOrUnknown(data['file_path']!, _filePathMeta),
      );
    } else if (isInserting) {
      context.missing(_filePathMeta);
    }
    if (data.containsKey('display_name')) {
      context.handle(
        _displayNameMeta,
        displayName.isAcceptableOrUnknown(
          data['display_name']!,
          _displayNameMeta,
        ),
      );
    }
    if (data.containsKey('recording_start')) {
      context.handle(
        _recordingStartMeta,
        recordingStart.isAcceptableOrUnknown(
          data['recording_start']!,
          _recordingStartMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_recordingStartMeta);
    }
    if (data.containsKey('recording_end')) {
      context.handle(
        _recordingEndMeta,
        recordingEnd.isAcceptableOrUnknown(
          data['recording_end']!,
          _recordingEndMeta,
        ),
      );
    }
    if (data.containsKey('file_size_bytes')) {
      context.handle(
        _fileSizeBytesMeta,
        fileSizeBytes.isAcceptableOrUnknown(
          data['file_size_bytes']!,
          _fileSizeBytesMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {recordingId};
  @override
  ConflictRecording map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ConflictRecording(
      recordingId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}recording_id'],
      )!,
      sessionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}session_id'],
      )!,
      filePath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}file_path'],
      )!,
      displayName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}display_name'],
      )!,
      recordingStart: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}recording_start'],
      )!,
      recordingEnd: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}recording_end'],
      ),
      fileSizeBytes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}file_size_bytes'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $ConflictRecordingsTable createAlias(String alias) {
    return $ConflictRecordingsTable(attachedDatabase, alias);
  }
}

class ConflictRecording extends DataClass
    implements Insertable<ConflictRecording> {
  final int recordingId;
  final String sessionId;
  final String filePath;
  final String displayName;
  final DateTime recordingStart;
  final DateTime? recordingEnd;
  final int? fileSizeBytes;
  final DateTime createdAt;
  const ConflictRecording({
    required this.recordingId,
    required this.sessionId,
    required this.filePath,
    required this.displayName,
    required this.recordingStart,
    this.recordingEnd,
    this.fileSizeBytes,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['recording_id'] = Variable<int>(recordingId);
    map['session_id'] = Variable<String>(sessionId);
    map['file_path'] = Variable<String>(filePath);
    map['display_name'] = Variable<String>(displayName);
    map['recording_start'] = Variable<DateTime>(recordingStart);
    if (!nullToAbsent || recordingEnd != null) {
      map['recording_end'] = Variable<DateTime>(recordingEnd);
    }
    if (!nullToAbsent || fileSizeBytes != null) {
      map['file_size_bytes'] = Variable<int>(fileSizeBytes);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  ConflictRecordingsCompanion toCompanion(bool nullToAbsent) {
    return ConflictRecordingsCompanion(
      recordingId: Value(recordingId),
      sessionId: Value(sessionId),
      filePath: Value(filePath),
      displayName: Value(displayName),
      recordingStart: Value(recordingStart),
      recordingEnd: recordingEnd == null && nullToAbsent
          ? const Value.absent()
          : Value(recordingEnd),
      fileSizeBytes: fileSizeBytes == null && nullToAbsent
          ? const Value.absent()
          : Value(fileSizeBytes),
      createdAt: Value(createdAt),
    );
  }

  factory ConflictRecording.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ConflictRecording(
      recordingId: serializer.fromJson<int>(json['recordingId']),
      sessionId: serializer.fromJson<String>(json['sessionId']),
      filePath: serializer.fromJson<String>(json['filePath']),
      displayName: serializer.fromJson<String>(json['displayName']),
      recordingStart: serializer.fromJson<DateTime>(json['recordingStart']),
      recordingEnd: serializer.fromJson<DateTime?>(json['recordingEnd']),
      fileSizeBytes: serializer.fromJson<int?>(json['fileSizeBytes']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'recordingId': serializer.toJson<int>(recordingId),
      'sessionId': serializer.toJson<String>(sessionId),
      'filePath': serializer.toJson<String>(filePath),
      'displayName': serializer.toJson<String>(displayName),
      'recordingStart': serializer.toJson<DateTime>(recordingStart),
      'recordingEnd': serializer.toJson<DateTime?>(recordingEnd),
      'fileSizeBytes': serializer.toJson<int?>(fileSizeBytes),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  ConflictRecording copyWith({
    int? recordingId,
    String? sessionId,
    String? filePath,
    String? displayName,
    DateTime? recordingStart,
    Value<DateTime?> recordingEnd = const Value.absent(),
    Value<int?> fileSizeBytes = const Value.absent(),
    DateTime? createdAt,
  }) => ConflictRecording(
    recordingId: recordingId ?? this.recordingId,
    sessionId: sessionId ?? this.sessionId,
    filePath: filePath ?? this.filePath,
    displayName: displayName ?? this.displayName,
    recordingStart: recordingStart ?? this.recordingStart,
    recordingEnd: recordingEnd.present ? recordingEnd.value : this.recordingEnd,
    fileSizeBytes: fileSizeBytes.present
        ? fileSizeBytes.value
        : this.fileSizeBytes,
    createdAt: createdAt ?? this.createdAt,
  );
  ConflictRecording copyWithCompanion(ConflictRecordingsCompanion data) {
    return ConflictRecording(
      recordingId: data.recordingId.present
          ? data.recordingId.value
          : this.recordingId,
      sessionId: data.sessionId.present ? data.sessionId.value : this.sessionId,
      filePath: data.filePath.present ? data.filePath.value : this.filePath,
      displayName: data.displayName.present
          ? data.displayName.value
          : this.displayName,
      recordingStart: data.recordingStart.present
          ? data.recordingStart.value
          : this.recordingStart,
      recordingEnd: data.recordingEnd.present
          ? data.recordingEnd.value
          : this.recordingEnd,
      fileSizeBytes: data.fileSizeBytes.present
          ? data.fileSizeBytes.value
          : this.fileSizeBytes,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ConflictRecording(')
          ..write('recordingId: $recordingId, ')
          ..write('sessionId: $sessionId, ')
          ..write('filePath: $filePath, ')
          ..write('displayName: $displayName, ')
          ..write('recordingStart: $recordingStart, ')
          ..write('recordingEnd: $recordingEnd, ')
          ..write('fileSizeBytes: $fileSizeBytes, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    recordingId,
    sessionId,
    filePath,
    displayName,
    recordingStart,
    recordingEnd,
    fileSizeBytes,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ConflictRecording &&
          other.recordingId == this.recordingId &&
          other.sessionId == this.sessionId &&
          other.filePath == this.filePath &&
          other.displayName == this.displayName &&
          other.recordingStart == this.recordingStart &&
          other.recordingEnd == this.recordingEnd &&
          other.fileSizeBytes == this.fileSizeBytes &&
          other.createdAt == this.createdAt);
}

class ConflictRecordingsCompanion extends UpdateCompanion<ConflictRecording> {
  final Value<int> recordingId;
  final Value<String> sessionId;
  final Value<String> filePath;
  final Value<String> displayName;
  final Value<DateTime> recordingStart;
  final Value<DateTime?> recordingEnd;
  final Value<int?> fileSizeBytes;
  final Value<DateTime> createdAt;
  const ConflictRecordingsCompanion({
    this.recordingId = const Value.absent(),
    this.sessionId = const Value.absent(),
    this.filePath = const Value.absent(),
    this.displayName = const Value.absent(),
    this.recordingStart = const Value.absent(),
    this.recordingEnd = const Value.absent(),
    this.fileSizeBytes = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  ConflictRecordingsCompanion.insert({
    this.recordingId = const Value.absent(),
    required String sessionId,
    required String filePath,
    this.displayName = const Value.absent(),
    required DateTime recordingStart,
    this.recordingEnd = const Value.absent(),
    this.fileSizeBytes = const Value.absent(),
    this.createdAt = const Value.absent(),
  }) : sessionId = Value(sessionId),
       filePath = Value(filePath),
       recordingStart = Value(recordingStart);
  static Insertable<ConflictRecording> custom({
    Expression<int>? recordingId,
    Expression<String>? sessionId,
    Expression<String>? filePath,
    Expression<String>? displayName,
    Expression<DateTime>? recordingStart,
    Expression<DateTime>? recordingEnd,
    Expression<int>? fileSizeBytes,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (recordingId != null) 'recording_id': recordingId,
      if (sessionId != null) 'session_id': sessionId,
      if (filePath != null) 'file_path': filePath,
      if (displayName != null) 'display_name': displayName,
      if (recordingStart != null) 'recording_start': recordingStart,
      if (recordingEnd != null) 'recording_end': recordingEnd,
      if (fileSizeBytes != null) 'file_size_bytes': fileSizeBytes,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  ConflictRecordingsCompanion copyWith({
    Value<int>? recordingId,
    Value<String>? sessionId,
    Value<String>? filePath,
    Value<String>? displayName,
    Value<DateTime>? recordingStart,
    Value<DateTime?>? recordingEnd,
    Value<int?>? fileSizeBytes,
    Value<DateTime>? createdAt,
  }) {
    return ConflictRecordingsCompanion(
      recordingId: recordingId ?? this.recordingId,
      sessionId: sessionId ?? this.sessionId,
      filePath: filePath ?? this.filePath,
      displayName: displayName ?? this.displayName,
      recordingStart: recordingStart ?? this.recordingStart,
      recordingEnd: recordingEnd ?? this.recordingEnd,
      fileSizeBytes: fileSizeBytes ?? this.fileSizeBytes,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (recordingId.present) {
      map['recording_id'] = Variable<int>(recordingId.value);
    }
    if (sessionId.present) {
      map['session_id'] = Variable<String>(sessionId.value);
    }
    if (filePath.present) {
      map['file_path'] = Variable<String>(filePath.value);
    }
    if (displayName.present) {
      map['display_name'] = Variable<String>(displayName.value);
    }
    if (recordingStart.present) {
      map['recording_start'] = Variable<DateTime>(recordingStart.value);
    }
    if (recordingEnd.present) {
      map['recording_end'] = Variable<DateTime>(recordingEnd.value);
    }
    if (fileSizeBytes.present) {
      map['file_size_bytes'] = Variable<int>(fileSizeBytes.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ConflictRecordingsCompanion(')
          ..write('recordingId: $recordingId, ')
          ..write('sessionId: $sessionId, ')
          ..write('filePath: $filePath, ')
          ..write('displayName: $displayName, ')
          ..write('recordingStart: $recordingStart, ')
          ..write('recordingEnd: $recordingEnd, ')
          ..write('fileSizeBytes: $fileSizeBytes, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $PartnersTable extends Partners with TableInfo<$PartnersTable, Partner> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PartnersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _partnerIdMeta = const VerificationMeta(
    'partnerId',
  );
  @override
  late final GeneratedColumn<int> partnerId = GeneratedColumn<int>(
    'partner_id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _globalPartnerIdMeta = const VerificationMeta(
    'globalPartnerId',
  );
  @override
  late final GeneratedColumn<int> globalPartnerId = GeneratedColumn<int>(
    'global_partner_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
    'user_id',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 8,
      maxTextLength: 64,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _displayNameMeta = const VerificationMeta(
    'displayName',
  );
  @override
  late final GeneratedColumn<String> displayName = GeneratedColumn<String>(
    'display_name',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 100,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _realNameMeta = const VerificationMeta(
    'realName',
  );
  @override
  late final GeneratedColumn<String> realName = GeneratedColumn<String>(
    'real_name',
    aliasedName,
    true,
    additionalChecks: GeneratedColumn.checkTextLength(maxTextLength: 100),
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _preferredPronounsMeta = const VerificationMeta(
    'preferredPronouns',
  );
  @override
  late final GeneratedColumn<String> preferredPronouns =
      GeneratedColumn<String>(
        'preferred_pronouns',
        aliasedName,
        true,
        additionalChecks: GeneratedColumn.checkTextLength(maxTextLength: 50),
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _bioMeta = const VerificationMeta('bio');
  @override
  late final GeneratedColumn<String> bio = GeneratedColumn<String>(
    'bio',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dateOfBirthMeta = const VerificationMeta(
    'dateOfBirth',
  );
  @override
  late final GeneratedColumn<DateTime> dateOfBirth = GeneratedColumn<DateTime>(
    'date_of_birth',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _ageRangeMeta = const VerificationMeta(
    'ageRange',
  );
  @override
  late final GeneratedColumn<String> ageRange = GeneratedColumn<String>(
    'age_range',
    aliasedName,
    true,
    additionalChecks: GeneratedColumn.checkTextLength(maxTextLength: 30),
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _phoneNumberMeta = const VerificationMeta(
    'phoneNumber',
  );
  @override
  late final GeneratedColumn<String> phoneNumber = GeneratedColumn<String>(
    'phone_number',
    aliasedName,
    true,
    additionalChecks: GeneratedColumn.checkTextLength(maxTextLength: 30),
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _emailAddressMeta = const VerificationMeta(
    'emailAddress',
  );
  @override
  late final GeneratedColumn<String> emailAddress = GeneratedColumn<String>(
    'email_address',
    aliasedName,
    true,
    additionalChecks: GeneratedColumn.checkTextLength(maxTextLength: 254),
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _emergencyContactMeta = const VerificationMeta(
    'emergencyContact',
  );
  @override
  late final GeneratedColumn<bool> emergencyContact = GeneratedColumn<bool>(
    'emergency_contact',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("emergency_contact" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _verificationLevelMeta = const VerificationMeta(
    'verificationLevel',
  );
  @override
  late final GeneratedColumn<int> verificationLevel = GeneratedColumn<int>(
    'verification_level',
    aliasedName,
    false,
    check: () => const CustomExpression(
      'verification_level >= 0 AND verification_level <= 4',
    ),
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _verificationMethodMeta =
      const VerificationMeta('verificationMethod');
  @override
  late final GeneratedColumn<String> verificationMethod =
      GeneratedColumn<String>(
        'verification_method',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _verificationTimestampMeta =
      const VerificationMeta('verificationTimestamp');
  @override
  late final GeneratedColumn<DateTime> verificationTimestamp =
      GeneratedColumn<DateTime>(
        'verification_timestamp',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _verificationExpiryMeta =
      const VerificationMeta('verificationExpiry');
  @override
  late final GeneratedColumn<DateTime> verificationExpiry =
      GeneratedColumn<DateTime>(
        'verification_expiry',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _trustScoreMeta = const VerificationMeta(
    'trustScore',
  );
  @override
  late final GeneratedColumn<double> trustScore = GeneratedColumn<double>(
    'trust_score',
    aliasedName,
    false,
    check: () =>
        const CustomExpression('trust_score >= 0.0 AND trust_score <= 10.0'),
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _profilePhotoUrlMeta = const VerificationMeta(
    'profilePhotoUrl',
  );
  @override
  late final GeneratedColumn<String> profilePhotoUrl = GeneratedColumn<String>(
    'profile_photo_url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _profilePhotosMeta = const VerificationMeta(
    'profilePhotos',
  );
  @override
  late final GeneratedColumn<String> profilePhotos = GeneratedColumn<String>(
    'profile_photos',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _socialMediaHandlesMeta =
      const VerificationMeta('socialMediaHandles');
  @override
  late final GeneratedColumn<String> socialMediaHandles =
      GeneratedColumn<String>(
        'social_media_handles',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _accessibilityNeedsMeta =
      const VerificationMeta('accessibilityNeeds');
  @override
  late final GeneratedColumn<String> accessibilityNeeds =
      GeneratedColumn<String>(
        'accessibility_needs',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _communicationPreferencesMeta =
      const VerificationMeta('communicationPreferences');
  @override
  late final GeneratedColumn<String> communicationPreferences =
      GeneratedColumn<String>(
        'communication_preferences',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _privacySettingsMeta = const VerificationMeta(
    'privacySettings',
  );
  @override
  late final GeneratedColumn<String> privacySettings = GeneratedColumn<String>(
    'privacy_settings',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _relationshipStatusMeta =
      const VerificationMeta('relationshipStatus');
  @override
  late final GeneratedColumn<String> relationshipStatus =
      GeneratedColumn<String>(
        'relationship_status',
        aliasedName,
        false,
        check: () => const CustomExpression(
          "relationship_status IN ('active', 'paused', 'ended', 'blocked')",
        ),
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('active'),
      );
  static const VerificationMeta _relationshipTypeMeta = const VerificationMeta(
    'relationshipType',
  );
  @override
  late final GeneratedColumn<String> relationshipType = GeneratedColumn<String>(
    'relationship_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('dating'),
  );
  static const VerificationMeta _relationshipStartDateMeta =
      const VerificationMeta('relationshipStartDate');
  @override
  late final GeneratedColumn<DateTime> relationshipStartDate =
      GeneratedColumn<DateTime>(
        'relationship_start_date',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _relationshipNotesMeta = const VerificationMeta(
    'relationshipNotes',
  );
  @override
  late final GeneratedColumn<String> relationshipNotes =
      GeneratedColumn<String>(
        'relationship_notes',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _isCurrentPartnerMeta = const VerificationMeta(
    'isCurrentPartner',
  );
  @override
  late final GeneratedColumn<bool> isCurrentPartner = GeneratedColumn<bool>(
    'is_current_partner',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_current_partner" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _practiceModeMeta = const VerificationMeta(
    'practiceMode',
  );
  @override
  late final GeneratedColumn<bool> practiceMode = GeneratedColumn<bool>(
    'practice_mode',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("practice_mode" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _totalSessionsMeta = const VerificationMeta(
    'totalSessions',
  );
  @override
  late final GeneratedColumn<int> totalSessions = GeneratedColumn<int>(
    'total_sessions',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _consentSettingsMetadataMeta =
      const VerificationMeta('consentSettingsMetadata');
  @override
  late final GeneratedColumn<String> consentSettingsMetadata =
      GeneratedColumn<String>(
        'consent_settings_metadata',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _syncStatusMeta = const VerificationMeta(
    'syncStatus',
  );
  @override
  late final GeneratedColumn<String> syncStatus = GeneratedColumn<String>(
    'sync_status',
    aliasedName,
    false,
    check: () => const CustomExpression(
      "sync_status IN ('pending', 'synced', 'failed')",
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('pending'),
  );
  static const VerificationMeta _lastSyncAttemptMeta = const VerificationMeta(
    'lastSyncAttempt',
  );
  @override
  late final GeneratedColumn<DateTime> lastSyncAttempt =
      GeneratedColumn<DateTime>(
        'last_sync_attempt',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _syncErrorMeta = const VerificationMeta(
    'syncError',
  );
  @override
  late final GeneratedColumn<String> syncError = GeneratedColumn<String>(
    'sync_error',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _retentionOverrideMeta = const VerificationMeta(
    'retentionOverride',
  );
  @override
  late final GeneratedColumn<String> retentionOverride =
      GeneratedColumn<String>(
        'retention_override',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    partnerId,
    globalPartnerId,
    userId,
    displayName,
    realName,
    preferredPronouns,
    bio,
    dateOfBirth,
    ageRange,
    phoneNumber,
    emailAddress,
    emergencyContact,
    verificationLevel,
    verificationMethod,
    verificationTimestamp,
    verificationExpiry,
    trustScore,
    profilePhotoUrl,
    profilePhotos,
    socialMediaHandles,
    accessibilityNeeds,
    communicationPreferences,
    privacySettings,
    relationshipStatus,
    relationshipType,
    relationshipStartDate,
    relationshipNotes,
    isCurrentPartner,
    practiceMode,
    totalSessions,
    consentSettingsMetadata,
    syncStatus,
    lastSyncAttempt,
    syncError,
    retentionOverride,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'partners';
  @override
  VerificationContext validateIntegrity(
    Insertable<Partner> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('partner_id')) {
      context.handle(
        _partnerIdMeta,
        partnerId.isAcceptableOrUnknown(data['partner_id']!, _partnerIdMeta),
      );
    }
    if (data.containsKey('global_partner_id')) {
      context.handle(
        _globalPartnerIdMeta,
        globalPartnerId.isAcceptableOrUnknown(
          data['global_partner_id']!,
          _globalPartnerIdMeta,
        ),
      );
    }
    if (data.containsKey('user_id')) {
      context.handle(
        _userIdMeta,
        userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta),
      );
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('display_name')) {
      context.handle(
        _displayNameMeta,
        displayName.isAcceptableOrUnknown(
          data['display_name']!,
          _displayNameMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_displayNameMeta);
    }
    if (data.containsKey('real_name')) {
      context.handle(
        _realNameMeta,
        realName.isAcceptableOrUnknown(data['real_name']!, _realNameMeta),
      );
    }
    if (data.containsKey('preferred_pronouns')) {
      context.handle(
        _preferredPronounsMeta,
        preferredPronouns.isAcceptableOrUnknown(
          data['preferred_pronouns']!,
          _preferredPronounsMeta,
        ),
      );
    }
    if (data.containsKey('bio')) {
      context.handle(
        _bioMeta,
        bio.isAcceptableOrUnknown(data['bio']!, _bioMeta),
      );
    }
    if (data.containsKey('date_of_birth')) {
      context.handle(
        _dateOfBirthMeta,
        dateOfBirth.isAcceptableOrUnknown(
          data['date_of_birth']!,
          _dateOfBirthMeta,
        ),
      );
    }
    if (data.containsKey('age_range')) {
      context.handle(
        _ageRangeMeta,
        ageRange.isAcceptableOrUnknown(data['age_range']!, _ageRangeMeta),
      );
    }
    if (data.containsKey('phone_number')) {
      context.handle(
        _phoneNumberMeta,
        phoneNumber.isAcceptableOrUnknown(
          data['phone_number']!,
          _phoneNumberMeta,
        ),
      );
    }
    if (data.containsKey('email_address')) {
      context.handle(
        _emailAddressMeta,
        emailAddress.isAcceptableOrUnknown(
          data['email_address']!,
          _emailAddressMeta,
        ),
      );
    }
    if (data.containsKey('emergency_contact')) {
      context.handle(
        _emergencyContactMeta,
        emergencyContact.isAcceptableOrUnknown(
          data['emergency_contact']!,
          _emergencyContactMeta,
        ),
      );
    }
    if (data.containsKey('verification_level')) {
      context.handle(
        _verificationLevelMeta,
        verificationLevel.isAcceptableOrUnknown(
          data['verification_level']!,
          _verificationLevelMeta,
        ),
      );
    }
    if (data.containsKey('verification_method')) {
      context.handle(
        _verificationMethodMeta,
        verificationMethod.isAcceptableOrUnknown(
          data['verification_method']!,
          _verificationMethodMeta,
        ),
      );
    }
    if (data.containsKey('verification_timestamp')) {
      context.handle(
        _verificationTimestampMeta,
        verificationTimestamp.isAcceptableOrUnknown(
          data['verification_timestamp']!,
          _verificationTimestampMeta,
        ),
      );
    }
    if (data.containsKey('verification_expiry')) {
      context.handle(
        _verificationExpiryMeta,
        verificationExpiry.isAcceptableOrUnknown(
          data['verification_expiry']!,
          _verificationExpiryMeta,
        ),
      );
    }
    if (data.containsKey('trust_score')) {
      context.handle(
        _trustScoreMeta,
        trustScore.isAcceptableOrUnknown(data['trust_score']!, _trustScoreMeta),
      );
    }
    if (data.containsKey('profile_photo_url')) {
      context.handle(
        _profilePhotoUrlMeta,
        profilePhotoUrl.isAcceptableOrUnknown(
          data['profile_photo_url']!,
          _profilePhotoUrlMeta,
        ),
      );
    }
    if (data.containsKey('profile_photos')) {
      context.handle(
        _profilePhotosMeta,
        profilePhotos.isAcceptableOrUnknown(
          data['profile_photos']!,
          _profilePhotosMeta,
        ),
      );
    }
    if (data.containsKey('social_media_handles')) {
      context.handle(
        _socialMediaHandlesMeta,
        socialMediaHandles.isAcceptableOrUnknown(
          data['social_media_handles']!,
          _socialMediaHandlesMeta,
        ),
      );
    }
    if (data.containsKey('accessibility_needs')) {
      context.handle(
        _accessibilityNeedsMeta,
        accessibilityNeeds.isAcceptableOrUnknown(
          data['accessibility_needs']!,
          _accessibilityNeedsMeta,
        ),
      );
    }
    if (data.containsKey('communication_preferences')) {
      context.handle(
        _communicationPreferencesMeta,
        communicationPreferences.isAcceptableOrUnknown(
          data['communication_preferences']!,
          _communicationPreferencesMeta,
        ),
      );
    }
    if (data.containsKey('privacy_settings')) {
      context.handle(
        _privacySettingsMeta,
        privacySettings.isAcceptableOrUnknown(
          data['privacy_settings']!,
          _privacySettingsMeta,
        ),
      );
    }
    if (data.containsKey('relationship_status')) {
      context.handle(
        _relationshipStatusMeta,
        relationshipStatus.isAcceptableOrUnknown(
          data['relationship_status']!,
          _relationshipStatusMeta,
        ),
      );
    }
    if (data.containsKey('relationship_type')) {
      context.handle(
        _relationshipTypeMeta,
        relationshipType.isAcceptableOrUnknown(
          data['relationship_type']!,
          _relationshipTypeMeta,
        ),
      );
    }
    if (data.containsKey('relationship_start_date')) {
      context.handle(
        _relationshipStartDateMeta,
        relationshipStartDate.isAcceptableOrUnknown(
          data['relationship_start_date']!,
          _relationshipStartDateMeta,
        ),
      );
    }
    if (data.containsKey('relationship_notes')) {
      context.handle(
        _relationshipNotesMeta,
        relationshipNotes.isAcceptableOrUnknown(
          data['relationship_notes']!,
          _relationshipNotesMeta,
        ),
      );
    }
    if (data.containsKey('is_current_partner')) {
      context.handle(
        _isCurrentPartnerMeta,
        isCurrentPartner.isAcceptableOrUnknown(
          data['is_current_partner']!,
          _isCurrentPartnerMeta,
        ),
      );
    }
    if (data.containsKey('practice_mode')) {
      context.handle(
        _practiceModeMeta,
        practiceMode.isAcceptableOrUnknown(
          data['practice_mode']!,
          _practiceModeMeta,
        ),
      );
    }
    if (data.containsKey('total_sessions')) {
      context.handle(
        _totalSessionsMeta,
        totalSessions.isAcceptableOrUnknown(
          data['total_sessions']!,
          _totalSessionsMeta,
        ),
      );
    }
    if (data.containsKey('consent_settings_metadata')) {
      context.handle(
        _consentSettingsMetadataMeta,
        consentSettingsMetadata.isAcceptableOrUnknown(
          data['consent_settings_metadata']!,
          _consentSettingsMetadataMeta,
        ),
      );
    }
    if (data.containsKey('sync_status')) {
      context.handle(
        _syncStatusMeta,
        syncStatus.isAcceptableOrUnknown(data['sync_status']!, _syncStatusMeta),
      );
    }
    if (data.containsKey('last_sync_attempt')) {
      context.handle(
        _lastSyncAttemptMeta,
        lastSyncAttempt.isAcceptableOrUnknown(
          data['last_sync_attempt']!,
          _lastSyncAttemptMeta,
        ),
      );
    }
    if (data.containsKey('sync_error')) {
      context.handle(
        _syncErrorMeta,
        syncError.isAcceptableOrUnknown(data['sync_error']!, _syncErrorMeta),
      );
    }
    if (data.containsKey('retention_override')) {
      context.handle(
        _retentionOverrideMeta,
        retentionOverride.isAcceptableOrUnknown(
          data['retention_override']!,
          _retentionOverrideMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {partnerId};
  @override
  Partner map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Partner(
      partnerId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}partner_id'],
      )!,
      globalPartnerId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}global_partner_id'],
      ),
      userId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_id'],
      )!,
      displayName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}display_name'],
      )!,
      realName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}real_name'],
      ),
      preferredPronouns: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}preferred_pronouns'],
      ),
      bio: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}bio'],
      ),
      dateOfBirth: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}date_of_birth'],
      ),
      ageRange: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}age_range'],
      ),
      phoneNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}phone_number'],
      ),
      emailAddress: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}email_address'],
      ),
      emergencyContact: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}emergency_contact'],
      )!,
      verificationLevel: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}verification_level'],
      )!,
      verificationMethod: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}verification_method'],
      ),
      verificationTimestamp: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}verification_timestamp'],
      ),
      verificationExpiry: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}verification_expiry'],
      ),
      trustScore: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}trust_score'],
      )!,
      profilePhotoUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}profile_photo_url'],
      ),
      profilePhotos: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}profile_photos'],
      ),
      socialMediaHandles: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}social_media_handles'],
      ),
      accessibilityNeeds: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}accessibility_needs'],
      ),
      communicationPreferences: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}communication_preferences'],
      ),
      privacySettings: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}privacy_settings'],
      ),
      relationshipStatus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}relationship_status'],
      )!,
      relationshipType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}relationship_type'],
      )!,
      relationshipStartDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}relationship_start_date'],
      ),
      relationshipNotes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}relationship_notes'],
      ),
      isCurrentPartner: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_current_partner'],
      )!,
      practiceMode: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}practice_mode'],
      )!,
      totalSessions: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}total_sessions'],
      )!,
      consentSettingsMetadata: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}consent_settings_metadata'],
      ),
      syncStatus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sync_status'],
      )!,
      lastSyncAttempt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_sync_attempt'],
      ),
      syncError: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sync_error'],
      ),
      retentionOverride: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}retention_override'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $PartnersTable createAlias(String alias) {
    return $PartnersTable(attachedDatabase, alias);
  }
}

class Partner extends DataClass implements Insertable<Partner> {
  final int partnerId;
  final int? globalPartnerId;
  final String userId;
  final String displayName;
  final String? realName;
  final String? preferredPronouns;
  final String? bio;
  final DateTime? dateOfBirth;
  final String? ageRange;
  final String? phoneNumber;
  final String? emailAddress;
  final bool emergencyContact;
  final int verificationLevel;
  final String? verificationMethod;
  final DateTime? verificationTimestamp;
  final DateTime? verificationExpiry;
  final double trustScore;
  final String? profilePhotoUrl;
  final String? profilePhotos;
  final String? socialMediaHandles;
  final String? accessibilityNeeds;
  final String? communicationPreferences;
  final String? privacySettings;
  final String relationshipStatus;
  final String relationshipType;
  final DateTime? relationshipStartDate;
  final String? relationshipNotes;
  final bool isCurrentPartner;
  final bool practiceMode;
  final int totalSessions;
  final String? consentSettingsMetadata;
  final String syncStatus;
  final DateTime? lastSyncAttempt;
  final String? syncError;
  final String? retentionOverride;
  final DateTime createdAt;
  final DateTime updatedAt;
  const Partner({
    required this.partnerId,
    this.globalPartnerId,
    required this.userId,
    required this.displayName,
    this.realName,
    this.preferredPronouns,
    this.bio,
    this.dateOfBirth,
    this.ageRange,
    this.phoneNumber,
    this.emailAddress,
    required this.emergencyContact,
    required this.verificationLevel,
    this.verificationMethod,
    this.verificationTimestamp,
    this.verificationExpiry,
    required this.trustScore,
    this.profilePhotoUrl,
    this.profilePhotos,
    this.socialMediaHandles,
    this.accessibilityNeeds,
    this.communicationPreferences,
    this.privacySettings,
    required this.relationshipStatus,
    required this.relationshipType,
    this.relationshipStartDate,
    this.relationshipNotes,
    required this.isCurrentPartner,
    required this.practiceMode,
    required this.totalSessions,
    this.consentSettingsMetadata,
    required this.syncStatus,
    this.lastSyncAttempt,
    this.syncError,
    this.retentionOverride,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['partner_id'] = Variable<int>(partnerId);
    if (!nullToAbsent || globalPartnerId != null) {
      map['global_partner_id'] = Variable<int>(globalPartnerId);
    }
    map['user_id'] = Variable<String>(userId);
    map['display_name'] = Variable<String>(displayName);
    if (!nullToAbsent || realName != null) {
      map['real_name'] = Variable<String>(realName);
    }
    if (!nullToAbsent || preferredPronouns != null) {
      map['preferred_pronouns'] = Variable<String>(preferredPronouns);
    }
    if (!nullToAbsent || bio != null) {
      map['bio'] = Variable<String>(bio);
    }
    if (!nullToAbsent || dateOfBirth != null) {
      map['date_of_birth'] = Variable<DateTime>(dateOfBirth);
    }
    if (!nullToAbsent || ageRange != null) {
      map['age_range'] = Variable<String>(ageRange);
    }
    if (!nullToAbsent || phoneNumber != null) {
      map['phone_number'] = Variable<String>(phoneNumber);
    }
    if (!nullToAbsent || emailAddress != null) {
      map['email_address'] = Variable<String>(emailAddress);
    }
    map['emergency_contact'] = Variable<bool>(emergencyContact);
    map['verification_level'] = Variable<int>(verificationLevel);
    if (!nullToAbsent || verificationMethod != null) {
      map['verification_method'] = Variable<String>(verificationMethod);
    }
    if (!nullToAbsent || verificationTimestamp != null) {
      map['verification_timestamp'] = Variable<DateTime>(verificationTimestamp);
    }
    if (!nullToAbsent || verificationExpiry != null) {
      map['verification_expiry'] = Variable<DateTime>(verificationExpiry);
    }
    map['trust_score'] = Variable<double>(trustScore);
    if (!nullToAbsent || profilePhotoUrl != null) {
      map['profile_photo_url'] = Variable<String>(profilePhotoUrl);
    }
    if (!nullToAbsent || profilePhotos != null) {
      map['profile_photos'] = Variable<String>(profilePhotos);
    }
    if (!nullToAbsent || socialMediaHandles != null) {
      map['social_media_handles'] = Variable<String>(socialMediaHandles);
    }
    if (!nullToAbsent || accessibilityNeeds != null) {
      map['accessibility_needs'] = Variable<String>(accessibilityNeeds);
    }
    if (!nullToAbsent || communicationPreferences != null) {
      map['communication_preferences'] = Variable<String>(
        communicationPreferences,
      );
    }
    if (!nullToAbsent || privacySettings != null) {
      map['privacy_settings'] = Variable<String>(privacySettings);
    }
    map['relationship_status'] = Variable<String>(relationshipStatus);
    map['relationship_type'] = Variable<String>(relationshipType);
    if (!nullToAbsent || relationshipStartDate != null) {
      map['relationship_start_date'] = Variable<DateTime>(
        relationshipStartDate,
      );
    }
    if (!nullToAbsent || relationshipNotes != null) {
      map['relationship_notes'] = Variable<String>(relationshipNotes);
    }
    map['is_current_partner'] = Variable<bool>(isCurrentPartner);
    map['practice_mode'] = Variable<bool>(practiceMode);
    map['total_sessions'] = Variable<int>(totalSessions);
    if (!nullToAbsent || consentSettingsMetadata != null) {
      map['consent_settings_metadata'] = Variable<String>(
        consentSettingsMetadata,
      );
    }
    map['sync_status'] = Variable<String>(syncStatus);
    if (!nullToAbsent || lastSyncAttempt != null) {
      map['last_sync_attempt'] = Variable<DateTime>(lastSyncAttempt);
    }
    if (!nullToAbsent || syncError != null) {
      map['sync_error'] = Variable<String>(syncError);
    }
    if (!nullToAbsent || retentionOverride != null) {
      map['retention_override'] = Variable<String>(retentionOverride);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  PartnersCompanion toCompanion(bool nullToAbsent) {
    return PartnersCompanion(
      partnerId: Value(partnerId),
      globalPartnerId: globalPartnerId == null && nullToAbsent
          ? const Value.absent()
          : Value(globalPartnerId),
      userId: Value(userId),
      displayName: Value(displayName),
      realName: realName == null && nullToAbsent
          ? const Value.absent()
          : Value(realName),
      preferredPronouns: preferredPronouns == null && nullToAbsent
          ? const Value.absent()
          : Value(preferredPronouns),
      bio: bio == null && nullToAbsent ? const Value.absent() : Value(bio),
      dateOfBirth: dateOfBirth == null && nullToAbsent
          ? const Value.absent()
          : Value(dateOfBirth),
      ageRange: ageRange == null && nullToAbsent
          ? const Value.absent()
          : Value(ageRange),
      phoneNumber: phoneNumber == null && nullToAbsent
          ? const Value.absent()
          : Value(phoneNumber),
      emailAddress: emailAddress == null && nullToAbsent
          ? const Value.absent()
          : Value(emailAddress),
      emergencyContact: Value(emergencyContact),
      verificationLevel: Value(verificationLevel),
      verificationMethod: verificationMethod == null && nullToAbsent
          ? const Value.absent()
          : Value(verificationMethod),
      verificationTimestamp: verificationTimestamp == null && nullToAbsent
          ? const Value.absent()
          : Value(verificationTimestamp),
      verificationExpiry: verificationExpiry == null && nullToAbsent
          ? const Value.absent()
          : Value(verificationExpiry),
      trustScore: Value(trustScore),
      profilePhotoUrl: profilePhotoUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(profilePhotoUrl),
      profilePhotos: profilePhotos == null && nullToAbsent
          ? const Value.absent()
          : Value(profilePhotos),
      socialMediaHandles: socialMediaHandles == null && nullToAbsent
          ? const Value.absent()
          : Value(socialMediaHandles),
      accessibilityNeeds: accessibilityNeeds == null && nullToAbsent
          ? const Value.absent()
          : Value(accessibilityNeeds),
      communicationPreferences: communicationPreferences == null && nullToAbsent
          ? const Value.absent()
          : Value(communicationPreferences),
      privacySettings: privacySettings == null && nullToAbsent
          ? const Value.absent()
          : Value(privacySettings),
      relationshipStatus: Value(relationshipStatus),
      relationshipType: Value(relationshipType),
      relationshipStartDate: relationshipStartDate == null && nullToAbsent
          ? const Value.absent()
          : Value(relationshipStartDate),
      relationshipNotes: relationshipNotes == null && nullToAbsent
          ? const Value.absent()
          : Value(relationshipNotes),
      isCurrentPartner: Value(isCurrentPartner),
      practiceMode: Value(practiceMode),
      totalSessions: Value(totalSessions),
      consentSettingsMetadata: consentSettingsMetadata == null && nullToAbsent
          ? const Value.absent()
          : Value(consentSettingsMetadata),
      syncStatus: Value(syncStatus),
      lastSyncAttempt: lastSyncAttempt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastSyncAttempt),
      syncError: syncError == null && nullToAbsent
          ? const Value.absent()
          : Value(syncError),
      retentionOverride: retentionOverride == null && nullToAbsent
          ? const Value.absent()
          : Value(retentionOverride),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory Partner.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Partner(
      partnerId: serializer.fromJson<int>(json['partnerId']),
      globalPartnerId: serializer.fromJson<int?>(json['globalPartnerId']),
      userId: serializer.fromJson<String>(json['userId']),
      displayName: serializer.fromJson<String>(json['displayName']),
      realName: serializer.fromJson<String?>(json['realName']),
      preferredPronouns: serializer.fromJson<String?>(
        json['preferredPronouns'],
      ),
      bio: serializer.fromJson<String?>(json['bio']),
      dateOfBirth: serializer.fromJson<DateTime?>(json['dateOfBirth']),
      ageRange: serializer.fromJson<String?>(json['ageRange']),
      phoneNumber: serializer.fromJson<String?>(json['phoneNumber']),
      emailAddress: serializer.fromJson<String?>(json['emailAddress']),
      emergencyContact: serializer.fromJson<bool>(json['emergencyContact']),
      verificationLevel: serializer.fromJson<int>(json['verificationLevel']),
      verificationMethod: serializer.fromJson<String?>(
        json['verificationMethod'],
      ),
      verificationTimestamp: serializer.fromJson<DateTime?>(
        json['verificationTimestamp'],
      ),
      verificationExpiry: serializer.fromJson<DateTime?>(
        json['verificationExpiry'],
      ),
      trustScore: serializer.fromJson<double>(json['trustScore']),
      profilePhotoUrl: serializer.fromJson<String?>(json['profilePhotoUrl']),
      profilePhotos: serializer.fromJson<String?>(json['profilePhotos']),
      socialMediaHandles: serializer.fromJson<String?>(
        json['socialMediaHandles'],
      ),
      accessibilityNeeds: serializer.fromJson<String?>(
        json['accessibilityNeeds'],
      ),
      communicationPreferences: serializer.fromJson<String?>(
        json['communicationPreferences'],
      ),
      privacySettings: serializer.fromJson<String?>(json['privacySettings']),
      relationshipStatus: serializer.fromJson<String>(
        json['relationshipStatus'],
      ),
      relationshipType: serializer.fromJson<String>(json['relationshipType']),
      relationshipStartDate: serializer.fromJson<DateTime?>(
        json['relationshipStartDate'],
      ),
      relationshipNotes: serializer.fromJson<String?>(
        json['relationshipNotes'],
      ),
      isCurrentPartner: serializer.fromJson<bool>(json['isCurrentPartner']),
      practiceMode: serializer.fromJson<bool>(json['practiceMode']),
      totalSessions: serializer.fromJson<int>(json['totalSessions']),
      consentSettingsMetadata: serializer.fromJson<String?>(
        json['consentSettingsMetadata'],
      ),
      syncStatus: serializer.fromJson<String>(json['syncStatus']),
      lastSyncAttempt: serializer.fromJson<DateTime?>(json['lastSyncAttempt']),
      syncError: serializer.fromJson<String?>(json['syncError']),
      retentionOverride: serializer.fromJson<String?>(
        json['retentionOverride'],
      ),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'partnerId': serializer.toJson<int>(partnerId),
      'globalPartnerId': serializer.toJson<int?>(globalPartnerId),
      'userId': serializer.toJson<String>(userId),
      'displayName': serializer.toJson<String>(displayName),
      'realName': serializer.toJson<String?>(realName),
      'preferredPronouns': serializer.toJson<String?>(preferredPronouns),
      'bio': serializer.toJson<String?>(bio),
      'dateOfBirth': serializer.toJson<DateTime?>(dateOfBirth),
      'ageRange': serializer.toJson<String?>(ageRange),
      'phoneNumber': serializer.toJson<String?>(phoneNumber),
      'emailAddress': serializer.toJson<String?>(emailAddress),
      'emergencyContact': serializer.toJson<bool>(emergencyContact),
      'verificationLevel': serializer.toJson<int>(verificationLevel),
      'verificationMethod': serializer.toJson<String?>(verificationMethod),
      'verificationTimestamp': serializer.toJson<DateTime?>(
        verificationTimestamp,
      ),
      'verificationExpiry': serializer.toJson<DateTime?>(verificationExpiry),
      'trustScore': serializer.toJson<double>(trustScore),
      'profilePhotoUrl': serializer.toJson<String?>(profilePhotoUrl),
      'profilePhotos': serializer.toJson<String?>(profilePhotos),
      'socialMediaHandles': serializer.toJson<String?>(socialMediaHandles),
      'accessibilityNeeds': serializer.toJson<String?>(accessibilityNeeds),
      'communicationPreferences': serializer.toJson<String?>(
        communicationPreferences,
      ),
      'privacySettings': serializer.toJson<String?>(privacySettings),
      'relationshipStatus': serializer.toJson<String>(relationshipStatus),
      'relationshipType': serializer.toJson<String>(relationshipType),
      'relationshipStartDate': serializer.toJson<DateTime?>(
        relationshipStartDate,
      ),
      'relationshipNotes': serializer.toJson<String?>(relationshipNotes),
      'isCurrentPartner': serializer.toJson<bool>(isCurrentPartner),
      'practiceMode': serializer.toJson<bool>(practiceMode),
      'totalSessions': serializer.toJson<int>(totalSessions),
      'consentSettingsMetadata': serializer.toJson<String?>(
        consentSettingsMetadata,
      ),
      'syncStatus': serializer.toJson<String>(syncStatus),
      'lastSyncAttempt': serializer.toJson<DateTime?>(lastSyncAttempt),
      'syncError': serializer.toJson<String?>(syncError),
      'retentionOverride': serializer.toJson<String?>(retentionOverride),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  Partner copyWith({
    int? partnerId,
    Value<int?> globalPartnerId = const Value.absent(),
    String? userId,
    String? displayName,
    Value<String?> realName = const Value.absent(),
    Value<String?> preferredPronouns = const Value.absent(),
    Value<String?> bio = const Value.absent(),
    Value<DateTime?> dateOfBirth = const Value.absent(),
    Value<String?> ageRange = const Value.absent(),
    Value<String?> phoneNumber = const Value.absent(),
    Value<String?> emailAddress = const Value.absent(),
    bool? emergencyContact,
    int? verificationLevel,
    Value<String?> verificationMethod = const Value.absent(),
    Value<DateTime?> verificationTimestamp = const Value.absent(),
    Value<DateTime?> verificationExpiry = const Value.absent(),
    double? trustScore,
    Value<String?> profilePhotoUrl = const Value.absent(),
    Value<String?> profilePhotos = const Value.absent(),
    Value<String?> socialMediaHandles = const Value.absent(),
    Value<String?> accessibilityNeeds = const Value.absent(),
    Value<String?> communicationPreferences = const Value.absent(),
    Value<String?> privacySettings = const Value.absent(),
    String? relationshipStatus,
    String? relationshipType,
    Value<DateTime?> relationshipStartDate = const Value.absent(),
    Value<String?> relationshipNotes = const Value.absent(),
    bool? isCurrentPartner,
    bool? practiceMode,
    int? totalSessions,
    Value<String?> consentSettingsMetadata = const Value.absent(),
    String? syncStatus,
    Value<DateTime?> lastSyncAttempt = const Value.absent(),
    Value<String?> syncError = const Value.absent(),
    Value<String?> retentionOverride = const Value.absent(),
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => Partner(
    partnerId: partnerId ?? this.partnerId,
    globalPartnerId: globalPartnerId.present
        ? globalPartnerId.value
        : this.globalPartnerId,
    userId: userId ?? this.userId,
    displayName: displayName ?? this.displayName,
    realName: realName.present ? realName.value : this.realName,
    preferredPronouns: preferredPronouns.present
        ? preferredPronouns.value
        : this.preferredPronouns,
    bio: bio.present ? bio.value : this.bio,
    dateOfBirth: dateOfBirth.present ? dateOfBirth.value : this.dateOfBirth,
    ageRange: ageRange.present ? ageRange.value : this.ageRange,
    phoneNumber: phoneNumber.present ? phoneNumber.value : this.phoneNumber,
    emailAddress: emailAddress.present ? emailAddress.value : this.emailAddress,
    emergencyContact: emergencyContact ?? this.emergencyContact,
    verificationLevel: verificationLevel ?? this.verificationLevel,
    verificationMethod: verificationMethod.present
        ? verificationMethod.value
        : this.verificationMethod,
    verificationTimestamp: verificationTimestamp.present
        ? verificationTimestamp.value
        : this.verificationTimestamp,
    verificationExpiry: verificationExpiry.present
        ? verificationExpiry.value
        : this.verificationExpiry,
    trustScore: trustScore ?? this.trustScore,
    profilePhotoUrl: profilePhotoUrl.present
        ? profilePhotoUrl.value
        : this.profilePhotoUrl,
    profilePhotos: profilePhotos.present
        ? profilePhotos.value
        : this.profilePhotos,
    socialMediaHandles: socialMediaHandles.present
        ? socialMediaHandles.value
        : this.socialMediaHandles,
    accessibilityNeeds: accessibilityNeeds.present
        ? accessibilityNeeds.value
        : this.accessibilityNeeds,
    communicationPreferences: communicationPreferences.present
        ? communicationPreferences.value
        : this.communicationPreferences,
    privacySettings: privacySettings.present
        ? privacySettings.value
        : this.privacySettings,
    relationshipStatus: relationshipStatus ?? this.relationshipStatus,
    relationshipType: relationshipType ?? this.relationshipType,
    relationshipStartDate: relationshipStartDate.present
        ? relationshipStartDate.value
        : this.relationshipStartDate,
    relationshipNotes: relationshipNotes.present
        ? relationshipNotes.value
        : this.relationshipNotes,
    isCurrentPartner: isCurrentPartner ?? this.isCurrentPartner,
    practiceMode: practiceMode ?? this.practiceMode,
    totalSessions: totalSessions ?? this.totalSessions,
    consentSettingsMetadata: consentSettingsMetadata.present
        ? consentSettingsMetadata.value
        : this.consentSettingsMetadata,
    syncStatus: syncStatus ?? this.syncStatus,
    lastSyncAttempt: lastSyncAttempt.present
        ? lastSyncAttempt.value
        : this.lastSyncAttempt,
    syncError: syncError.present ? syncError.value : this.syncError,
    retentionOverride: retentionOverride.present
        ? retentionOverride.value
        : this.retentionOverride,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  Partner copyWithCompanion(PartnersCompanion data) {
    return Partner(
      partnerId: data.partnerId.present ? data.partnerId.value : this.partnerId,
      globalPartnerId: data.globalPartnerId.present
          ? data.globalPartnerId.value
          : this.globalPartnerId,
      userId: data.userId.present ? data.userId.value : this.userId,
      displayName: data.displayName.present
          ? data.displayName.value
          : this.displayName,
      realName: data.realName.present ? data.realName.value : this.realName,
      preferredPronouns: data.preferredPronouns.present
          ? data.preferredPronouns.value
          : this.preferredPronouns,
      bio: data.bio.present ? data.bio.value : this.bio,
      dateOfBirth: data.dateOfBirth.present
          ? data.dateOfBirth.value
          : this.dateOfBirth,
      ageRange: data.ageRange.present ? data.ageRange.value : this.ageRange,
      phoneNumber: data.phoneNumber.present
          ? data.phoneNumber.value
          : this.phoneNumber,
      emailAddress: data.emailAddress.present
          ? data.emailAddress.value
          : this.emailAddress,
      emergencyContact: data.emergencyContact.present
          ? data.emergencyContact.value
          : this.emergencyContact,
      verificationLevel: data.verificationLevel.present
          ? data.verificationLevel.value
          : this.verificationLevel,
      verificationMethod: data.verificationMethod.present
          ? data.verificationMethod.value
          : this.verificationMethod,
      verificationTimestamp: data.verificationTimestamp.present
          ? data.verificationTimestamp.value
          : this.verificationTimestamp,
      verificationExpiry: data.verificationExpiry.present
          ? data.verificationExpiry.value
          : this.verificationExpiry,
      trustScore: data.trustScore.present
          ? data.trustScore.value
          : this.trustScore,
      profilePhotoUrl: data.profilePhotoUrl.present
          ? data.profilePhotoUrl.value
          : this.profilePhotoUrl,
      profilePhotos: data.profilePhotos.present
          ? data.profilePhotos.value
          : this.profilePhotos,
      socialMediaHandles: data.socialMediaHandles.present
          ? data.socialMediaHandles.value
          : this.socialMediaHandles,
      accessibilityNeeds: data.accessibilityNeeds.present
          ? data.accessibilityNeeds.value
          : this.accessibilityNeeds,
      communicationPreferences: data.communicationPreferences.present
          ? data.communicationPreferences.value
          : this.communicationPreferences,
      privacySettings: data.privacySettings.present
          ? data.privacySettings.value
          : this.privacySettings,
      relationshipStatus: data.relationshipStatus.present
          ? data.relationshipStatus.value
          : this.relationshipStatus,
      relationshipType: data.relationshipType.present
          ? data.relationshipType.value
          : this.relationshipType,
      relationshipStartDate: data.relationshipStartDate.present
          ? data.relationshipStartDate.value
          : this.relationshipStartDate,
      relationshipNotes: data.relationshipNotes.present
          ? data.relationshipNotes.value
          : this.relationshipNotes,
      isCurrentPartner: data.isCurrentPartner.present
          ? data.isCurrentPartner.value
          : this.isCurrentPartner,
      practiceMode: data.practiceMode.present
          ? data.practiceMode.value
          : this.practiceMode,
      totalSessions: data.totalSessions.present
          ? data.totalSessions.value
          : this.totalSessions,
      consentSettingsMetadata: data.consentSettingsMetadata.present
          ? data.consentSettingsMetadata.value
          : this.consentSettingsMetadata,
      syncStatus: data.syncStatus.present
          ? data.syncStatus.value
          : this.syncStatus,
      lastSyncAttempt: data.lastSyncAttempt.present
          ? data.lastSyncAttempt.value
          : this.lastSyncAttempt,
      syncError: data.syncError.present ? data.syncError.value : this.syncError,
      retentionOverride: data.retentionOverride.present
          ? data.retentionOverride.value
          : this.retentionOverride,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Partner(')
          ..write('partnerId: $partnerId, ')
          ..write('globalPartnerId: $globalPartnerId, ')
          ..write('userId: $userId, ')
          ..write('displayName: $displayName, ')
          ..write('realName: $realName, ')
          ..write('preferredPronouns: $preferredPronouns, ')
          ..write('bio: $bio, ')
          ..write('dateOfBirth: $dateOfBirth, ')
          ..write('ageRange: $ageRange, ')
          ..write('phoneNumber: $phoneNumber, ')
          ..write('emailAddress: $emailAddress, ')
          ..write('emergencyContact: $emergencyContact, ')
          ..write('verificationLevel: $verificationLevel, ')
          ..write('verificationMethod: $verificationMethod, ')
          ..write('verificationTimestamp: $verificationTimestamp, ')
          ..write('verificationExpiry: $verificationExpiry, ')
          ..write('trustScore: $trustScore, ')
          ..write('profilePhotoUrl: $profilePhotoUrl, ')
          ..write('profilePhotos: $profilePhotos, ')
          ..write('socialMediaHandles: $socialMediaHandles, ')
          ..write('accessibilityNeeds: $accessibilityNeeds, ')
          ..write('communicationPreferences: $communicationPreferences, ')
          ..write('privacySettings: $privacySettings, ')
          ..write('relationshipStatus: $relationshipStatus, ')
          ..write('relationshipType: $relationshipType, ')
          ..write('relationshipStartDate: $relationshipStartDate, ')
          ..write('relationshipNotes: $relationshipNotes, ')
          ..write('isCurrentPartner: $isCurrentPartner, ')
          ..write('practiceMode: $practiceMode, ')
          ..write('totalSessions: $totalSessions, ')
          ..write('consentSettingsMetadata: $consentSettingsMetadata, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('lastSyncAttempt: $lastSyncAttempt, ')
          ..write('syncError: $syncError, ')
          ..write('retentionOverride: $retentionOverride, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    partnerId,
    globalPartnerId,
    userId,
    displayName,
    realName,
    preferredPronouns,
    bio,
    dateOfBirth,
    ageRange,
    phoneNumber,
    emailAddress,
    emergencyContact,
    verificationLevel,
    verificationMethod,
    verificationTimestamp,
    verificationExpiry,
    trustScore,
    profilePhotoUrl,
    profilePhotos,
    socialMediaHandles,
    accessibilityNeeds,
    communicationPreferences,
    privacySettings,
    relationshipStatus,
    relationshipType,
    relationshipStartDate,
    relationshipNotes,
    isCurrentPartner,
    practiceMode,
    totalSessions,
    consentSettingsMetadata,
    syncStatus,
    lastSyncAttempt,
    syncError,
    retentionOverride,
    createdAt,
    updatedAt,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Partner &&
          other.partnerId == this.partnerId &&
          other.globalPartnerId == this.globalPartnerId &&
          other.userId == this.userId &&
          other.displayName == this.displayName &&
          other.realName == this.realName &&
          other.preferredPronouns == this.preferredPronouns &&
          other.bio == this.bio &&
          other.dateOfBirth == this.dateOfBirth &&
          other.ageRange == this.ageRange &&
          other.phoneNumber == this.phoneNumber &&
          other.emailAddress == this.emailAddress &&
          other.emergencyContact == this.emergencyContact &&
          other.verificationLevel == this.verificationLevel &&
          other.verificationMethod == this.verificationMethod &&
          other.verificationTimestamp == this.verificationTimestamp &&
          other.verificationExpiry == this.verificationExpiry &&
          other.trustScore == this.trustScore &&
          other.profilePhotoUrl == this.profilePhotoUrl &&
          other.profilePhotos == this.profilePhotos &&
          other.socialMediaHandles == this.socialMediaHandles &&
          other.accessibilityNeeds == this.accessibilityNeeds &&
          other.communicationPreferences == this.communicationPreferences &&
          other.privacySettings == this.privacySettings &&
          other.relationshipStatus == this.relationshipStatus &&
          other.relationshipType == this.relationshipType &&
          other.relationshipStartDate == this.relationshipStartDate &&
          other.relationshipNotes == this.relationshipNotes &&
          other.isCurrentPartner == this.isCurrentPartner &&
          other.practiceMode == this.practiceMode &&
          other.totalSessions == this.totalSessions &&
          other.consentSettingsMetadata == this.consentSettingsMetadata &&
          other.syncStatus == this.syncStatus &&
          other.lastSyncAttempt == this.lastSyncAttempt &&
          other.syncError == this.syncError &&
          other.retentionOverride == this.retentionOverride &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class PartnersCompanion extends UpdateCompanion<Partner> {
  final Value<int> partnerId;
  final Value<int?> globalPartnerId;
  final Value<String> userId;
  final Value<String> displayName;
  final Value<String?> realName;
  final Value<String?> preferredPronouns;
  final Value<String?> bio;
  final Value<DateTime?> dateOfBirth;
  final Value<String?> ageRange;
  final Value<String?> phoneNumber;
  final Value<String?> emailAddress;
  final Value<bool> emergencyContact;
  final Value<int> verificationLevel;
  final Value<String?> verificationMethod;
  final Value<DateTime?> verificationTimestamp;
  final Value<DateTime?> verificationExpiry;
  final Value<double> trustScore;
  final Value<String?> profilePhotoUrl;
  final Value<String?> profilePhotos;
  final Value<String?> socialMediaHandles;
  final Value<String?> accessibilityNeeds;
  final Value<String?> communicationPreferences;
  final Value<String?> privacySettings;
  final Value<String> relationshipStatus;
  final Value<String> relationshipType;
  final Value<DateTime?> relationshipStartDate;
  final Value<String?> relationshipNotes;
  final Value<bool> isCurrentPartner;
  final Value<bool> practiceMode;
  final Value<int> totalSessions;
  final Value<String?> consentSettingsMetadata;
  final Value<String> syncStatus;
  final Value<DateTime?> lastSyncAttempt;
  final Value<String?> syncError;
  final Value<String?> retentionOverride;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  const PartnersCompanion({
    this.partnerId = const Value.absent(),
    this.globalPartnerId = const Value.absent(),
    this.userId = const Value.absent(),
    this.displayName = const Value.absent(),
    this.realName = const Value.absent(),
    this.preferredPronouns = const Value.absent(),
    this.bio = const Value.absent(),
    this.dateOfBirth = const Value.absent(),
    this.ageRange = const Value.absent(),
    this.phoneNumber = const Value.absent(),
    this.emailAddress = const Value.absent(),
    this.emergencyContact = const Value.absent(),
    this.verificationLevel = const Value.absent(),
    this.verificationMethod = const Value.absent(),
    this.verificationTimestamp = const Value.absent(),
    this.verificationExpiry = const Value.absent(),
    this.trustScore = const Value.absent(),
    this.profilePhotoUrl = const Value.absent(),
    this.profilePhotos = const Value.absent(),
    this.socialMediaHandles = const Value.absent(),
    this.accessibilityNeeds = const Value.absent(),
    this.communicationPreferences = const Value.absent(),
    this.privacySettings = const Value.absent(),
    this.relationshipStatus = const Value.absent(),
    this.relationshipType = const Value.absent(),
    this.relationshipStartDate = const Value.absent(),
    this.relationshipNotes = const Value.absent(),
    this.isCurrentPartner = const Value.absent(),
    this.practiceMode = const Value.absent(),
    this.totalSessions = const Value.absent(),
    this.consentSettingsMetadata = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.lastSyncAttempt = const Value.absent(),
    this.syncError = const Value.absent(),
    this.retentionOverride = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  PartnersCompanion.insert({
    this.partnerId = const Value.absent(),
    this.globalPartnerId = const Value.absent(),
    required String userId,
    required String displayName,
    this.realName = const Value.absent(),
    this.preferredPronouns = const Value.absent(),
    this.bio = const Value.absent(),
    this.dateOfBirth = const Value.absent(),
    this.ageRange = const Value.absent(),
    this.phoneNumber = const Value.absent(),
    this.emailAddress = const Value.absent(),
    this.emergencyContact = const Value.absent(),
    this.verificationLevel = const Value.absent(),
    this.verificationMethod = const Value.absent(),
    this.verificationTimestamp = const Value.absent(),
    this.verificationExpiry = const Value.absent(),
    this.trustScore = const Value.absent(),
    this.profilePhotoUrl = const Value.absent(),
    this.profilePhotos = const Value.absent(),
    this.socialMediaHandles = const Value.absent(),
    this.accessibilityNeeds = const Value.absent(),
    this.communicationPreferences = const Value.absent(),
    this.privacySettings = const Value.absent(),
    this.relationshipStatus = const Value.absent(),
    this.relationshipType = const Value.absent(),
    this.relationshipStartDate = const Value.absent(),
    this.relationshipNotes = const Value.absent(),
    this.isCurrentPartner = const Value.absent(),
    this.practiceMode = const Value.absent(),
    this.totalSessions = const Value.absent(),
    this.consentSettingsMetadata = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.lastSyncAttempt = const Value.absent(),
    this.syncError = const Value.absent(),
    this.retentionOverride = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  }) : userId = Value(userId),
       displayName = Value(displayName);
  static Insertable<Partner> custom({
    Expression<int>? partnerId,
    Expression<int>? globalPartnerId,
    Expression<String>? userId,
    Expression<String>? displayName,
    Expression<String>? realName,
    Expression<String>? preferredPronouns,
    Expression<String>? bio,
    Expression<DateTime>? dateOfBirth,
    Expression<String>? ageRange,
    Expression<String>? phoneNumber,
    Expression<String>? emailAddress,
    Expression<bool>? emergencyContact,
    Expression<int>? verificationLevel,
    Expression<String>? verificationMethod,
    Expression<DateTime>? verificationTimestamp,
    Expression<DateTime>? verificationExpiry,
    Expression<double>? trustScore,
    Expression<String>? profilePhotoUrl,
    Expression<String>? profilePhotos,
    Expression<String>? socialMediaHandles,
    Expression<String>? accessibilityNeeds,
    Expression<String>? communicationPreferences,
    Expression<String>? privacySettings,
    Expression<String>? relationshipStatus,
    Expression<String>? relationshipType,
    Expression<DateTime>? relationshipStartDate,
    Expression<String>? relationshipNotes,
    Expression<bool>? isCurrentPartner,
    Expression<bool>? practiceMode,
    Expression<int>? totalSessions,
    Expression<String>? consentSettingsMetadata,
    Expression<String>? syncStatus,
    Expression<DateTime>? lastSyncAttempt,
    Expression<String>? syncError,
    Expression<String>? retentionOverride,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (partnerId != null) 'partner_id': partnerId,
      if (globalPartnerId != null) 'global_partner_id': globalPartnerId,
      if (userId != null) 'user_id': userId,
      if (displayName != null) 'display_name': displayName,
      if (realName != null) 'real_name': realName,
      if (preferredPronouns != null) 'preferred_pronouns': preferredPronouns,
      if (bio != null) 'bio': bio,
      if (dateOfBirth != null) 'date_of_birth': dateOfBirth,
      if (ageRange != null) 'age_range': ageRange,
      if (phoneNumber != null) 'phone_number': phoneNumber,
      if (emailAddress != null) 'email_address': emailAddress,
      if (emergencyContact != null) 'emergency_contact': emergencyContact,
      if (verificationLevel != null) 'verification_level': verificationLevel,
      if (verificationMethod != null) 'verification_method': verificationMethod,
      if (verificationTimestamp != null)
        'verification_timestamp': verificationTimestamp,
      if (verificationExpiry != null) 'verification_expiry': verificationExpiry,
      if (trustScore != null) 'trust_score': trustScore,
      if (profilePhotoUrl != null) 'profile_photo_url': profilePhotoUrl,
      if (profilePhotos != null) 'profile_photos': profilePhotos,
      if (socialMediaHandles != null)
        'social_media_handles': socialMediaHandles,
      if (accessibilityNeeds != null) 'accessibility_needs': accessibilityNeeds,
      if (communicationPreferences != null)
        'communication_preferences': communicationPreferences,
      if (privacySettings != null) 'privacy_settings': privacySettings,
      if (relationshipStatus != null) 'relationship_status': relationshipStatus,
      if (relationshipType != null) 'relationship_type': relationshipType,
      if (relationshipStartDate != null)
        'relationship_start_date': relationshipStartDate,
      if (relationshipNotes != null) 'relationship_notes': relationshipNotes,
      if (isCurrentPartner != null) 'is_current_partner': isCurrentPartner,
      if (practiceMode != null) 'practice_mode': practiceMode,
      if (totalSessions != null) 'total_sessions': totalSessions,
      if (consentSettingsMetadata != null)
        'consent_settings_metadata': consentSettingsMetadata,
      if (syncStatus != null) 'sync_status': syncStatus,
      if (lastSyncAttempt != null) 'last_sync_attempt': lastSyncAttempt,
      if (syncError != null) 'sync_error': syncError,
      if (retentionOverride != null) 'retention_override': retentionOverride,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  PartnersCompanion copyWith({
    Value<int>? partnerId,
    Value<int?>? globalPartnerId,
    Value<String>? userId,
    Value<String>? displayName,
    Value<String?>? realName,
    Value<String?>? preferredPronouns,
    Value<String?>? bio,
    Value<DateTime?>? dateOfBirth,
    Value<String?>? ageRange,
    Value<String?>? phoneNumber,
    Value<String?>? emailAddress,
    Value<bool>? emergencyContact,
    Value<int>? verificationLevel,
    Value<String?>? verificationMethod,
    Value<DateTime?>? verificationTimestamp,
    Value<DateTime?>? verificationExpiry,
    Value<double>? trustScore,
    Value<String?>? profilePhotoUrl,
    Value<String?>? profilePhotos,
    Value<String?>? socialMediaHandles,
    Value<String?>? accessibilityNeeds,
    Value<String?>? communicationPreferences,
    Value<String?>? privacySettings,
    Value<String>? relationshipStatus,
    Value<String>? relationshipType,
    Value<DateTime?>? relationshipStartDate,
    Value<String?>? relationshipNotes,
    Value<bool>? isCurrentPartner,
    Value<bool>? practiceMode,
    Value<int>? totalSessions,
    Value<String?>? consentSettingsMetadata,
    Value<String>? syncStatus,
    Value<DateTime?>? lastSyncAttempt,
    Value<String?>? syncError,
    Value<String?>? retentionOverride,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
  }) {
    return PartnersCompanion(
      partnerId: partnerId ?? this.partnerId,
      globalPartnerId: globalPartnerId ?? this.globalPartnerId,
      userId: userId ?? this.userId,
      displayName: displayName ?? this.displayName,
      realName: realName ?? this.realName,
      preferredPronouns: preferredPronouns ?? this.preferredPronouns,
      bio: bio ?? this.bio,
      dateOfBirth: dateOfBirth ?? this.dateOfBirth,
      ageRange: ageRange ?? this.ageRange,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      emailAddress: emailAddress ?? this.emailAddress,
      emergencyContact: emergencyContact ?? this.emergencyContact,
      verificationLevel: verificationLevel ?? this.verificationLevel,
      verificationMethod: verificationMethod ?? this.verificationMethod,
      verificationTimestamp:
          verificationTimestamp ?? this.verificationTimestamp,
      verificationExpiry: verificationExpiry ?? this.verificationExpiry,
      trustScore: trustScore ?? this.trustScore,
      profilePhotoUrl: profilePhotoUrl ?? this.profilePhotoUrl,
      profilePhotos: profilePhotos ?? this.profilePhotos,
      socialMediaHandles: socialMediaHandles ?? this.socialMediaHandles,
      accessibilityNeeds: accessibilityNeeds ?? this.accessibilityNeeds,
      communicationPreferences:
          communicationPreferences ?? this.communicationPreferences,
      privacySettings: privacySettings ?? this.privacySettings,
      relationshipStatus: relationshipStatus ?? this.relationshipStatus,
      relationshipType: relationshipType ?? this.relationshipType,
      relationshipStartDate:
          relationshipStartDate ?? this.relationshipStartDate,
      relationshipNotes: relationshipNotes ?? this.relationshipNotes,
      isCurrentPartner: isCurrentPartner ?? this.isCurrentPartner,
      practiceMode: practiceMode ?? this.practiceMode,
      totalSessions: totalSessions ?? this.totalSessions,
      consentSettingsMetadata:
          consentSettingsMetadata ?? this.consentSettingsMetadata,
      syncStatus: syncStatus ?? this.syncStatus,
      lastSyncAttempt: lastSyncAttempt ?? this.lastSyncAttempt,
      syncError: syncError ?? this.syncError,
      retentionOverride: retentionOverride ?? this.retentionOverride,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (partnerId.present) {
      map['partner_id'] = Variable<int>(partnerId.value);
    }
    if (globalPartnerId.present) {
      map['global_partner_id'] = Variable<int>(globalPartnerId.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (displayName.present) {
      map['display_name'] = Variable<String>(displayName.value);
    }
    if (realName.present) {
      map['real_name'] = Variable<String>(realName.value);
    }
    if (preferredPronouns.present) {
      map['preferred_pronouns'] = Variable<String>(preferredPronouns.value);
    }
    if (bio.present) {
      map['bio'] = Variable<String>(bio.value);
    }
    if (dateOfBirth.present) {
      map['date_of_birth'] = Variable<DateTime>(dateOfBirth.value);
    }
    if (ageRange.present) {
      map['age_range'] = Variable<String>(ageRange.value);
    }
    if (phoneNumber.present) {
      map['phone_number'] = Variable<String>(phoneNumber.value);
    }
    if (emailAddress.present) {
      map['email_address'] = Variable<String>(emailAddress.value);
    }
    if (emergencyContact.present) {
      map['emergency_contact'] = Variable<bool>(emergencyContact.value);
    }
    if (verificationLevel.present) {
      map['verification_level'] = Variable<int>(verificationLevel.value);
    }
    if (verificationMethod.present) {
      map['verification_method'] = Variable<String>(verificationMethod.value);
    }
    if (verificationTimestamp.present) {
      map['verification_timestamp'] = Variable<DateTime>(
        verificationTimestamp.value,
      );
    }
    if (verificationExpiry.present) {
      map['verification_expiry'] = Variable<DateTime>(verificationExpiry.value);
    }
    if (trustScore.present) {
      map['trust_score'] = Variable<double>(trustScore.value);
    }
    if (profilePhotoUrl.present) {
      map['profile_photo_url'] = Variable<String>(profilePhotoUrl.value);
    }
    if (profilePhotos.present) {
      map['profile_photos'] = Variable<String>(profilePhotos.value);
    }
    if (socialMediaHandles.present) {
      map['social_media_handles'] = Variable<String>(socialMediaHandles.value);
    }
    if (accessibilityNeeds.present) {
      map['accessibility_needs'] = Variable<String>(accessibilityNeeds.value);
    }
    if (communicationPreferences.present) {
      map['communication_preferences'] = Variable<String>(
        communicationPreferences.value,
      );
    }
    if (privacySettings.present) {
      map['privacy_settings'] = Variable<String>(privacySettings.value);
    }
    if (relationshipStatus.present) {
      map['relationship_status'] = Variable<String>(relationshipStatus.value);
    }
    if (relationshipType.present) {
      map['relationship_type'] = Variable<String>(relationshipType.value);
    }
    if (relationshipStartDate.present) {
      map['relationship_start_date'] = Variable<DateTime>(
        relationshipStartDate.value,
      );
    }
    if (relationshipNotes.present) {
      map['relationship_notes'] = Variable<String>(relationshipNotes.value);
    }
    if (isCurrentPartner.present) {
      map['is_current_partner'] = Variable<bool>(isCurrentPartner.value);
    }
    if (practiceMode.present) {
      map['practice_mode'] = Variable<bool>(practiceMode.value);
    }
    if (totalSessions.present) {
      map['total_sessions'] = Variable<int>(totalSessions.value);
    }
    if (consentSettingsMetadata.present) {
      map['consent_settings_metadata'] = Variable<String>(
        consentSettingsMetadata.value,
      );
    }
    if (syncStatus.present) {
      map['sync_status'] = Variable<String>(syncStatus.value);
    }
    if (lastSyncAttempt.present) {
      map['last_sync_attempt'] = Variable<DateTime>(lastSyncAttempt.value);
    }
    if (syncError.present) {
      map['sync_error'] = Variable<String>(syncError.value);
    }
    if (retentionOverride.present) {
      map['retention_override'] = Variable<String>(retentionOverride.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PartnersCompanion(')
          ..write('partnerId: $partnerId, ')
          ..write('globalPartnerId: $globalPartnerId, ')
          ..write('userId: $userId, ')
          ..write('displayName: $displayName, ')
          ..write('realName: $realName, ')
          ..write('preferredPronouns: $preferredPronouns, ')
          ..write('bio: $bio, ')
          ..write('dateOfBirth: $dateOfBirth, ')
          ..write('ageRange: $ageRange, ')
          ..write('phoneNumber: $phoneNumber, ')
          ..write('emailAddress: $emailAddress, ')
          ..write('emergencyContact: $emergencyContact, ')
          ..write('verificationLevel: $verificationLevel, ')
          ..write('verificationMethod: $verificationMethod, ')
          ..write('verificationTimestamp: $verificationTimestamp, ')
          ..write('verificationExpiry: $verificationExpiry, ')
          ..write('trustScore: $trustScore, ')
          ..write('profilePhotoUrl: $profilePhotoUrl, ')
          ..write('profilePhotos: $profilePhotos, ')
          ..write('socialMediaHandles: $socialMediaHandles, ')
          ..write('accessibilityNeeds: $accessibilityNeeds, ')
          ..write('communicationPreferences: $communicationPreferences, ')
          ..write('privacySettings: $privacySettings, ')
          ..write('relationshipStatus: $relationshipStatus, ')
          ..write('relationshipType: $relationshipType, ')
          ..write('relationshipStartDate: $relationshipStartDate, ')
          ..write('relationshipNotes: $relationshipNotes, ')
          ..write('isCurrentPartner: $isCurrentPartner, ')
          ..write('practiceMode: $practiceMode, ')
          ..write('totalSessions: $totalSessions, ')
          ..write('consentSettingsMetadata: $consentSettingsMetadata, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('lastSyncAttempt: $lastSyncAttempt, ')
          ..write('syncError: $syncError, ')
          ..write('retentionOverride: $retentionOverride, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $PartnerVerificationsTable extends PartnerVerifications
    with TableInfo<$PartnerVerificationsTable, PartnerVerification> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PartnerVerificationsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _verificationIdMeta = const VerificationMeta(
    'verificationId',
  );
  @override
  late final GeneratedColumn<int> verificationId = GeneratedColumn<int>(
    'verification_id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _partnerIdMeta = const VerificationMeta(
    'partnerId',
  );
  @override
  late final GeneratedColumn<int> partnerId = GeneratedColumn<int>(
    'partner_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _verificationTypeMeta = const VerificationMeta(
    'verificationType',
  );
  @override
  late final GeneratedColumn<String> verificationType = GeneratedColumn<String>(
    'verification_type',
    aliasedName,
    false,
    check: () => const CustomExpression(
      "verification_type IN ('photo', 'mutual', 'id', 'social')",
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _verificationStatusMeta =
      const VerificationMeta('verificationStatus');
  @override
  late final GeneratedColumn<String>
  verificationStatus = GeneratedColumn<String>(
    'verification_status',
    aliasedName,
    false,
    check: () => const CustomExpression(
      "verification_status IN ('pending', 'approved', 'rejected', 'expired')",
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _verificationDataMeta = const VerificationMeta(
    'verificationData',
  );
  @override
  late final GeneratedColumn<String> verificationData = GeneratedColumn<String>(
    'verification_data',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _verifiedByMeta = const VerificationMeta(
    'verifiedBy',
  );
  @override
  late final GeneratedColumn<String> verifiedBy = GeneratedColumn<String>(
    'verified_by',
    aliasedName,
    true,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 8,
      maxTextLength: 64,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _verifiedAtMeta = const VerificationMeta(
    'verifiedAt',
  );
  @override
  late final GeneratedColumn<DateTime> verifiedAt = GeneratedColumn<DateTime>(
    'verified_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _expiresAtMeta = const VerificationMeta(
    'expiresAt',
  );
  @override
  late final GeneratedColumn<DateTime> expiresAt = GeneratedColumn<DateTime>(
    'expires_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _verificationNotesMeta = const VerificationMeta(
    'verificationNotes',
  );
  @override
  late final GeneratedColumn<String> verificationNotes =
      GeneratedColumn<String>(
        'verification_notes',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    verificationId,
    partnerId,
    verificationType,
    verificationStatus,
    verificationData,
    verifiedBy,
    verifiedAt,
    expiresAt,
    verificationNotes,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'partner_verifications';
  @override
  VerificationContext validateIntegrity(
    Insertable<PartnerVerification> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('verification_id')) {
      context.handle(
        _verificationIdMeta,
        verificationId.isAcceptableOrUnknown(
          data['verification_id']!,
          _verificationIdMeta,
        ),
      );
    }
    if (data.containsKey('partner_id')) {
      context.handle(
        _partnerIdMeta,
        partnerId.isAcceptableOrUnknown(data['partner_id']!, _partnerIdMeta),
      );
    } else if (isInserting) {
      context.missing(_partnerIdMeta);
    }
    if (data.containsKey('verification_type')) {
      context.handle(
        _verificationTypeMeta,
        verificationType.isAcceptableOrUnknown(
          data['verification_type']!,
          _verificationTypeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_verificationTypeMeta);
    }
    if (data.containsKey('verification_status')) {
      context.handle(
        _verificationStatusMeta,
        verificationStatus.isAcceptableOrUnknown(
          data['verification_status']!,
          _verificationStatusMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_verificationStatusMeta);
    }
    if (data.containsKey('verification_data')) {
      context.handle(
        _verificationDataMeta,
        verificationData.isAcceptableOrUnknown(
          data['verification_data']!,
          _verificationDataMeta,
        ),
      );
    }
    if (data.containsKey('verified_by')) {
      context.handle(
        _verifiedByMeta,
        verifiedBy.isAcceptableOrUnknown(data['verified_by']!, _verifiedByMeta),
      );
    }
    if (data.containsKey('verified_at')) {
      context.handle(
        _verifiedAtMeta,
        verifiedAt.isAcceptableOrUnknown(data['verified_at']!, _verifiedAtMeta),
      );
    }
    if (data.containsKey('expires_at')) {
      context.handle(
        _expiresAtMeta,
        expiresAt.isAcceptableOrUnknown(data['expires_at']!, _expiresAtMeta),
      );
    }
    if (data.containsKey('verification_notes')) {
      context.handle(
        _verificationNotesMeta,
        verificationNotes.isAcceptableOrUnknown(
          data['verification_notes']!,
          _verificationNotesMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {verificationId};
  @override
  PartnerVerification map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PartnerVerification(
      verificationId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}verification_id'],
      )!,
      partnerId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}partner_id'],
      )!,
      verificationType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}verification_type'],
      )!,
      verificationStatus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}verification_status'],
      )!,
      verificationData: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}verification_data'],
      ),
      verifiedBy: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}verified_by'],
      ),
      verifiedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}verified_at'],
      ),
      expiresAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}expires_at'],
      ),
      verificationNotes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}verification_notes'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $PartnerVerificationsTable createAlias(String alias) {
    return $PartnerVerificationsTable(attachedDatabase, alias);
  }
}

class PartnerVerification extends DataClass
    implements Insertable<PartnerVerification> {
  final int verificationId;
  final int partnerId;
  final String verificationType;
  final String verificationStatus;
  final String? verificationData;
  final String? verifiedBy;
  final DateTime? verifiedAt;
  final DateTime? expiresAt;
  final String? verificationNotes;
  final DateTime createdAt;
  const PartnerVerification({
    required this.verificationId,
    required this.partnerId,
    required this.verificationType,
    required this.verificationStatus,
    this.verificationData,
    this.verifiedBy,
    this.verifiedAt,
    this.expiresAt,
    this.verificationNotes,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['verification_id'] = Variable<int>(verificationId);
    map['partner_id'] = Variable<int>(partnerId);
    map['verification_type'] = Variable<String>(verificationType);
    map['verification_status'] = Variable<String>(verificationStatus);
    if (!nullToAbsent || verificationData != null) {
      map['verification_data'] = Variable<String>(verificationData);
    }
    if (!nullToAbsent || verifiedBy != null) {
      map['verified_by'] = Variable<String>(verifiedBy);
    }
    if (!nullToAbsent || verifiedAt != null) {
      map['verified_at'] = Variable<DateTime>(verifiedAt);
    }
    if (!nullToAbsent || expiresAt != null) {
      map['expires_at'] = Variable<DateTime>(expiresAt);
    }
    if (!nullToAbsent || verificationNotes != null) {
      map['verification_notes'] = Variable<String>(verificationNotes);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  PartnerVerificationsCompanion toCompanion(bool nullToAbsent) {
    return PartnerVerificationsCompanion(
      verificationId: Value(verificationId),
      partnerId: Value(partnerId),
      verificationType: Value(verificationType),
      verificationStatus: Value(verificationStatus),
      verificationData: verificationData == null && nullToAbsent
          ? const Value.absent()
          : Value(verificationData),
      verifiedBy: verifiedBy == null && nullToAbsent
          ? const Value.absent()
          : Value(verifiedBy),
      verifiedAt: verifiedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(verifiedAt),
      expiresAt: expiresAt == null && nullToAbsent
          ? const Value.absent()
          : Value(expiresAt),
      verificationNotes: verificationNotes == null && nullToAbsent
          ? const Value.absent()
          : Value(verificationNotes),
      createdAt: Value(createdAt),
    );
  }

  factory PartnerVerification.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PartnerVerification(
      verificationId: serializer.fromJson<int>(json['verificationId']),
      partnerId: serializer.fromJson<int>(json['partnerId']),
      verificationType: serializer.fromJson<String>(json['verificationType']),
      verificationStatus: serializer.fromJson<String>(
        json['verificationStatus'],
      ),
      verificationData: serializer.fromJson<String?>(json['verificationData']),
      verifiedBy: serializer.fromJson<String?>(json['verifiedBy']),
      verifiedAt: serializer.fromJson<DateTime?>(json['verifiedAt']),
      expiresAt: serializer.fromJson<DateTime?>(json['expiresAt']),
      verificationNotes: serializer.fromJson<String?>(
        json['verificationNotes'],
      ),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'verificationId': serializer.toJson<int>(verificationId),
      'partnerId': serializer.toJson<int>(partnerId),
      'verificationType': serializer.toJson<String>(verificationType),
      'verificationStatus': serializer.toJson<String>(verificationStatus),
      'verificationData': serializer.toJson<String?>(verificationData),
      'verifiedBy': serializer.toJson<String?>(verifiedBy),
      'verifiedAt': serializer.toJson<DateTime?>(verifiedAt),
      'expiresAt': serializer.toJson<DateTime?>(expiresAt),
      'verificationNotes': serializer.toJson<String?>(verificationNotes),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  PartnerVerification copyWith({
    int? verificationId,
    int? partnerId,
    String? verificationType,
    String? verificationStatus,
    Value<String?> verificationData = const Value.absent(),
    Value<String?> verifiedBy = const Value.absent(),
    Value<DateTime?> verifiedAt = const Value.absent(),
    Value<DateTime?> expiresAt = const Value.absent(),
    Value<String?> verificationNotes = const Value.absent(),
    DateTime? createdAt,
  }) => PartnerVerification(
    verificationId: verificationId ?? this.verificationId,
    partnerId: partnerId ?? this.partnerId,
    verificationType: verificationType ?? this.verificationType,
    verificationStatus: verificationStatus ?? this.verificationStatus,
    verificationData: verificationData.present
        ? verificationData.value
        : this.verificationData,
    verifiedBy: verifiedBy.present ? verifiedBy.value : this.verifiedBy,
    verifiedAt: verifiedAt.present ? verifiedAt.value : this.verifiedAt,
    expiresAt: expiresAt.present ? expiresAt.value : this.expiresAt,
    verificationNotes: verificationNotes.present
        ? verificationNotes.value
        : this.verificationNotes,
    createdAt: createdAt ?? this.createdAt,
  );
  PartnerVerification copyWithCompanion(PartnerVerificationsCompanion data) {
    return PartnerVerification(
      verificationId: data.verificationId.present
          ? data.verificationId.value
          : this.verificationId,
      partnerId: data.partnerId.present ? data.partnerId.value : this.partnerId,
      verificationType: data.verificationType.present
          ? data.verificationType.value
          : this.verificationType,
      verificationStatus: data.verificationStatus.present
          ? data.verificationStatus.value
          : this.verificationStatus,
      verificationData: data.verificationData.present
          ? data.verificationData.value
          : this.verificationData,
      verifiedBy: data.verifiedBy.present
          ? data.verifiedBy.value
          : this.verifiedBy,
      verifiedAt: data.verifiedAt.present
          ? data.verifiedAt.value
          : this.verifiedAt,
      expiresAt: data.expiresAt.present ? data.expiresAt.value : this.expiresAt,
      verificationNotes: data.verificationNotes.present
          ? data.verificationNotes.value
          : this.verificationNotes,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PartnerVerification(')
          ..write('verificationId: $verificationId, ')
          ..write('partnerId: $partnerId, ')
          ..write('verificationType: $verificationType, ')
          ..write('verificationStatus: $verificationStatus, ')
          ..write('verificationData: $verificationData, ')
          ..write('verifiedBy: $verifiedBy, ')
          ..write('verifiedAt: $verifiedAt, ')
          ..write('expiresAt: $expiresAt, ')
          ..write('verificationNotes: $verificationNotes, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    verificationId,
    partnerId,
    verificationType,
    verificationStatus,
    verificationData,
    verifiedBy,
    verifiedAt,
    expiresAt,
    verificationNotes,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PartnerVerification &&
          other.verificationId == this.verificationId &&
          other.partnerId == this.partnerId &&
          other.verificationType == this.verificationType &&
          other.verificationStatus == this.verificationStatus &&
          other.verificationData == this.verificationData &&
          other.verifiedBy == this.verifiedBy &&
          other.verifiedAt == this.verifiedAt &&
          other.expiresAt == this.expiresAt &&
          other.verificationNotes == this.verificationNotes &&
          other.createdAt == this.createdAt);
}

class PartnerVerificationsCompanion
    extends UpdateCompanion<PartnerVerification> {
  final Value<int> verificationId;
  final Value<int> partnerId;
  final Value<String> verificationType;
  final Value<String> verificationStatus;
  final Value<String?> verificationData;
  final Value<String?> verifiedBy;
  final Value<DateTime?> verifiedAt;
  final Value<DateTime?> expiresAt;
  final Value<String?> verificationNotes;
  final Value<DateTime> createdAt;
  const PartnerVerificationsCompanion({
    this.verificationId = const Value.absent(),
    this.partnerId = const Value.absent(),
    this.verificationType = const Value.absent(),
    this.verificationStatus = const Value.absent(),
    this.verificationData = const Value.absent(),
    this.verifiedBy = const Value.absent(),
    this.verifiedAt = const Value.absent(),
    this.expiresAt = const Value.absent(),
    this.verificationNotes = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  PartnerVerificationsCompanion.insert({
    this.verificationId = const Value.absent(),
    required int partnerId,
    required String verificationType,
    required String verificationStatus,
    this.verificationData = const Value.absent(),
    this.verifiedBy = const Value.absent(),
    this.verifiedAt = const Value.absent(),
    this.expiresAt = const Value.absent(),
    this.verificationNotes = const Value.absent(),
    this.createdAt = const Value.absent(),
  }) : partnerId = Value(partnerId),
       verificationType = Value(verificationType),
       verificationStatus = Value(verificationStatus);
  static Insertable<PartnerVerification> custom({
    Expression<int>? verificationId,
    Expression<int>? partnerId,
    Expression<String>? verificationType,
    Expression<String>? verificationStatus,
    Expression<String>? verificationData,
    Expression<String>? verifiedBy,
    Expression<DateTime>? verifiedAt,
    Expression<DateTime>? expiresAt,
    Expression<String>? verificationNotes,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (verificationId != null) 'verification_id': verificationId,
      if (partnerId != null) 'partner_id': partnerId,
      if (verificationType != null) 'verification_type': verificationType,
      if (verificationStatus != null) 'verification_status': verificationStatus,
      if (verificationData != null) 'verification_data': verificationData,
      if (verifiedBy != null) 'verified_by': verifiedBy,
      if (verifiedAt != null) 'verified_at': verifiedAt,
      if (expiresAt != null) 'expires_at': expiresAt,
      if (verificationNotes != null) 'verification_notes': verificationNotes,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  PartnerVerificationsCompanion copyWith({
    Value<int>? verificationId,
    Value<int>? partnerId,
    Value<String>? verificationType,
    Value<String>? verificationStatus,
    Value<String?>? verificationData,
    Value<String?>? verifiedBy,
    Value<DateTime?>? verifiedAt,
    Value<DateTime?>? expiresAt,
    Value<String?>? verificationNotes,
    Value<DateTime>? createdAt,
  }) {
    return PartnerVerificationsCompanion(
      verificationId: verificationId ?? this.verificationId,
      partnerId: partnerId ?? this.partnerId,
      verificationType: verificationType ?? this.verificationType,
      verificationStatus: verificationStatus ?? this.verificationStatus,
      verificationData: verificationData ?? this.verificationData,
      verifiedBy: verifiedBy ?? this.verifiedBy,
      verifiedAt: verifiedAt ?? this.verifiedAt,
      expiresAt: expiresAt ?? this.expiresAt,
      verificationNotes: verificationNotes ?? this.verificationNotes,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (verificationId.present) {
      map['verification_id'] = Variable<int>(verificationId.value);
    }
    if (partnerId.present) {
      map['partner_id'] = Variable<int>(partnerId.value);
    }
    if (verificationType.present) {
      map['verification_type'] = Variable<String>(verificationType.value);
    }
    if (verificationStatus.present) {
      map['verification_status'] = Variable<String>(verificationStatus.value);
    }
    if (verificationData.present) {
      map['verification_data'] = Variable<String>(verificationData.value);
    }
    if (verifiedBy.present) {
      map['verified_by'] = Variable<String>(verifiedBy.value);
    }
    if (verifiedAt.present) {
      map['verified_at'] = Variable<DateTime>(verifiedAt.value);
    }
    if (expiresAt.present) {
      map['expires_at'] = Variable<DateTime>(expiresAt.value);
    }
    if (verificationNotes.present) {
      map['verification_notes'] = Variable<String>(verificationNotes.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PartnerVerificationsCompanion(')
          ..write('verificationId: $verificationId, ')
          ..write('partnerId: $partnerId, ')
          ..write('verificationType: $verificationType, ')
          ..write('verificationStatus: $verificationStatus, ')
          ..write('verificationData: $verificationData, ')
          ..write('verifiedBy: $verifiedBy, ')
          ..write('verifiedAt: $verifiedAt, ')
          ..write('expiresAt: $expiresAt, ')
          ..write('verificationNotes: $verificationNotes, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $PartnerDevicesTable extends PartnerDevices
    with TableInfo<$PartnerDevicesTable, PartnerDevice> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PartnerDevicesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _deviceIdMeta = const VerificationMeta(
    'deviceId',
  );
  @override
  late final GeneratedColumn<int> deviceId = GeneratedColumn<int>(
    'device_id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _partnerIdMeta = const VerificationMeta(
    'partnerId',
  );
  @override
  late final GeneratedColumn<int> partnerId = GeneratedColumn<int>(
    'partner_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deviceTypeMeta = const VerificationMeta(
    'deviceType',
  );
  @override
  late final GeneratedColumn<String> deviceType = GeneratedColumn<String>(
    'device_type',
    aliasedName,
    false,
    check: () => const CustomExpression(
      "device_type IN ('bluetooth', 'phone', 'wearable')",
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deviceIdentifierMeta = const VerificationMeta(
    'deviceIdentifier',
  );
  @override
  late final GeneratedColumn<String> deviceIdentifier = GeneratedColumn<String>(
    'device_identifier',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deviceNameMeta = const VerificationMeta(
    'deviceName',
  );
  @override
  late final GeneratedColumn<String> deviceName = GeneratedColumn<String>(
    'device_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _trustLevelMeta = const VerificationMeta(
    'trustLevel',
  );
  @override
  late final GeneratedColumn<int> trustLevel = GeneratedColumn<int>(
    'trust_level',
    aliasedName,
    false,
    check: () =>
        const CustomExpression('trust_level >= 1 AND trust_level <= 5'),
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _lastSeenMeta = const VerificationMeta(
    'lastSeen',
  );
  @override
  late final GeneratedColumn<DateTime> lastSeen = GeneratedColumn<DateTime>(
    'last_seen',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isActiveMeta = const VerificationMeta(
    'isActive',
  );
  @override
  late final GeneratedColumn<bool> isActive = GeneratedColumn<bool>(
    'is_active',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_active" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _referenceRssiMeta = const VerificationMeta(
    'referenceRssi',
  );
  @override
  late final GeneratedColumn<int> referenceRssi = GeneratedColumn<int>(
    'reference_rssi',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _proximityOptInMeta = const VerificationMeta(
    'proximityOptIn',
  );
  @override
  late final GeneratedColumn<bool> proximityOptIn = GeneratedColumn<bool>(
    'proximity_opt_in',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("proximity_opt_in" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _partnerOptInSeenMeta = const VerificationMeta(
    'partnerOptInSeen',
  );
  @override
  late final GeneratedColumn<bool> partnerOptInSeen = GeneratedColumn<bool>(
    'partner_opt_in_seen',
    aliasedName,
    true,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("partner_opt_in_seen" IN (0, 1))',
    ),
  );
  static const VerificationMeta _partnerOptInSeenAtMeta =
      const VerificationMeta('partnerOptInSeenAt');
  @override
  late final GeneratedColumn<String> partnerOptInSeenAt =
      GeneratedColumn<String>(
        'partner_opt_in_seen_at',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _partnerPlatformMeta = const VerificationMeta(
    'partnerPlatform',
  );
  @override
  late final GeneratedColumn<String> partnerPlatform = GeneratedColumn<String>(
    'partner_platform',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    deviceId,
    partnerId,
    deviceType,
    deviceIdentifier,
    deviceName,
    trustLevel,
    lastSeen,
    isActive,
    createdAt,
    referenceRssi,
    proximityOptIn,
    partnerOptInSeen,
    partnerOptInSeenAt,
    partnerPlatform,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'partner_devices';
  @override
  VerificationContext validateIntegrity(
    Insertable<PartnerDevice> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('device_id')) {
      context.handle(
        _deviceIdMeta,
        deviceId.isAcceptableOrUnknown(data['device_id']!, _deviceIdMeta),
      );
    }
    if (data.containsKey('partner_id')) {
      context.handle(
        _partnerIdMeta,
        partnerId.isAcceptableOrUnknown(data['partner_id']!, _partnerIdMeta),
      );
    } else if (isInserting) {
      context.missing(_partnerIdMeta);
    }
    if (data.containsKey('device_type')) {
      context.handle(
        _deviceTypeMeta,
        deviceType.isAcceptableOrUnknown(data['device_type']!, _deviceTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_deviceTypeMeta);
    }
    if (data.containsKey('device_identifier')) {
      context.handle(
        _deviceIdentifierMeta,
        deviceIdentifier.isAcceptableOrUnknown(
          data['device_identifier']!,
          _deviceIdentifierMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_deviceIdentifierMeta);
    }
    if (data.containsKey('device_name')) {
      context.handle(
        _deviceNameMeta,
        deviceName.isAcceptableOrUnknown(data['device_name']!, _deviceNameMeta),
      );
    }
    if (data.containsKey('trust_level')) {
      context.handle(
        _trustLevelMeta,
        trustLevel.isAcceptableOrUnknown(data['trust_level']!, _trustLevelMeta),
      );
    }
    if (data.containsKey('last_seen')) {
      context.handle(
        _lastSeenMeta,
        lastSeen.isAcceptableOrUnknown(data['last_seen']!, _lastSeenMeta),
      );
    }
    if (data.containsKey('is_active')) {
      context.handle(
        _isActiveMeta,
        isActive.isAcceptableOrUnknown(data['is_active']!, _isActiveMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('reference_rssi')) {
      context.handle(
        _referenceRssiMeta,
        referenceRssi.isAcceptableOrUnknown(
          data['reference_rssi']!,
          _referenceRssiMeta,
        ),
      );
    }
    if (data.containsKey('proximity_opt_in')) {
      context.handle(
        _proximityOptInMeta,
        proximityOptIn.isAcceptableOrUnknown(
          data['proximity_opt_in']!,
          _proximityOptInMeta,
        ),
      );
    }
    if (data.containsKey('partner_opt_in_seen')) {
      context.handle(
        _partnerOptInSeenMeta,
        partnerOptInSeen.isAcceptableOrUnknown(
          data['partner_opt_in_seen']!,
          _partnerOptInSeenMeta,
        ),
      );
    }
    if (data.containsKey('partner_opt_in_seen_at')) {
      context.handle(
        _partnerOptInSeenAtMeta,
        partnerOptInSeenAt.isAcceptableOrUnknown(
          data['partner_opt_in_seen_at']!,
          _partnerOptInSeenAtMeta,
        ),
      );
    }
    if (data.containsKey('partner_platform')) {
      context.handle(
        _partnerPlatformMeta,
        partnerPlatform.isAcceptableOrUnknown(
          data['partner_platform']!,
          _partnerPlatformMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {deviceId};
  @override
  PartnerDevice map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PartnerDevice(
      deviceId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}device_id'],
      )!,
      partnerId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}partner_id'],
      )!,
      deviceType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}device_type'],
      )!,
      deviceIdentifier: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}device_identifier'],
      )!,
      deviceName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}device_name'],
      ),
      trustLevel: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}trust_level'],
      )!,
      lastSeen: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_seen'],
      ),
      isActive: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_active'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      referenceRssi: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}reference_rssi'],
      ),
      proximityOptIn: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}proximity_opt_in'],
      )!,
      partnerOptInSeen: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}partner_opt_in_seen'],
      ),
      partnerOptInSeenAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}partner_opt_in_seen_at'],
      ),
      partnerPlatform: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}partner_platform'],
      ),
    );
  }

  @override
  $PartnerDevicesTable createAlias(String alias) {
    return $PartnerDevicesTable(attachedDatabase, alias);
  }
}

class PartnerDevice extends DataClass implements Insertable<PartnerDevice> {
  final int deviceId;
  final int partnerId;
  final String deviceType;
  final String deviceIdentifier;
  final String? deviceName;
  final int trustLevel;
  final DateTime? lastSeen;
  final bool isActive;
  final DateTime createdAt;
  final int? referenceRssi;
  final bool proximityOptIn;
  final bool? partnerOptInSeen;
  final String? partnerOptInSeenAt;
  final String? partnerPlatform;
  const PartnerDevice({
    required this.deviceId,
    required this.partnerId,
    required this.deviceType,
    required this.deviceIdentifier,
    this.deviceName,
    required this.trustLevel,
    this.lastSeen,
    required this.isActive,
    required this.createdAt,
    this.referenceRssi,
    required this.proximityOptIn,
    this.partnerOptInSeen,
    this.partnerOptInSeenAt,
    this.partnerPlatform,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['device_id'] = Variable<int>(deviceId);
    map['partner_id'] = Variable<int>(partnerId);
    map['device_type'] = Variable<String>(deviceType);
    map['device_identifier'] = Variable<String>(deviceIdentifier);
    if (!nullToAbsent || deviceName != null) {
      map['device_name'] = Variable<String>(deviceName);
    }
    map['trust_level'] = Variable<int>(trustLevel);
    if (!nullToAbsent || lastSeen != null) {
      map['last_seen'] = Variable<DateTime>(lastSeen);
    }
    map['is_active'] = Variable<bool>(isActive);
    map['created_at'] = Variable<DateTime>(createdAt);
    if (!nullToAbsent || referenceRssi != null) {
      map['reference_rssi'] = Variable<int>(referenceRssi);
    }
    map['proximity_opt_in'] = Variable<bool>(proximityOptIn);
    if (!nullToAbsent || partnerOptInSeen != null) {
      map['partner_opt_in_seen'] = Variable<bool>(partnerOptInSeen);
    }
    if (!nullToAbsent || partnerOptInSeenAt != null) {
      map['partner_opt_in_seen_at'] = Variable<String>(partnerOptInSeenAt);
    }
    if (!nullToAbsent || partnerPlatform != null) {
      map['partner_platform'] = Variable<String>(partnerPlatform);
    }
    return map;
  }

  PartnerDevicesCompanion toCompanion(bool nullToAbsent) {
    return PartnerDevicesCompanion(
      deviceId: Value(deviceId),
      partnerId: Value(partnerId),
      deviceType: Value(deviceType),
      deviceIdentifier: Value(deviceIdentifier),
      deviceName: deviceName == null && nullToAbsent
          ? const Value.absent()
          : Value(deviceName),
      trustLevel: Value(trustLevel),
      lastSeen: lastSeen == null && nullToAbsent
          ? const Value.absent()
          : Value(lastSeen),
      isActive: Value(isActive),
      createdAt: Value(createdAt),
      referenceRssi: referenceRssi == null && nullToAbsent
          ? const Value.absent()
          : Value(referenceRssi),
      proximityOptIn: Value(proximityOptIn),
      partnerOptInSeen: partnerOptInSeen == null && nullToAbsent
          ? const Value.absent()
          : Value(partnerOptInSeen),
      partnerOptInSeenAt: partnerOptInSeenAt == null && nullToAbsent
          ? const Value.absent()
          : Value(partnerOptInSeenAt),
      partnerPlatform: partnerPlatform == null && nullToAbsent
          ? const Value.absent()
          : Value(partnerPlatform),
    );
  }

  factory PartnerDevice.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PartnerDevice(
      deviceId: serializer.fromJson<int>(json['deviceId']),
      partnerId: serializer.fromJson<int>(json['partnerId']),
      deviceType: serializer.fromJson<String>(json['deviceType']),
      deviceIdentifier: serializer.fromJson<String>(json['deviceIdentifier']),
      deviceName: serializer.fromJson<String?>(json['deviceName']),
      trustLevel: serializer.fromJson<int>(json['trustLevel']),
      lastSeen: serializer.fromJson<DateTime?>(json['lastSeen']),
      isActive: serializer.fromJson<bool>(json['isActive']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      referenceRssi: serializer.fromJson<int?>(json['referenceRssi']),
      proximityOptIn: serializer.fromJson<bool>(json['proximityOptIn']),
      partnerOptInSeen: serializer.fromJson<bool?>(json['partnerOptInSeen']),
      partnerOptInSeenAt: serializer.fromJson<String?>(
        json['partnerOptInSeenAt'],
      ),
      partnerPlatform: serializer.fromJson<String?>(json['partnerPlatform']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'deviceId': serializer.toJson<int>(deviceId),
      'partnerId': serializer.toJson<int>(partnerId),
      'deviceType': serializer.toJson<String>(deviceType),
      'deviceIdentifier': serializer.toJson<String>(deviceIdentifier),
      'deviceName': serializer.toJson<String?>(deviceName),
      'trustLevel': serializer.toJson<int>(trustLevel),
      'lastSeen': serializer.toJson<DateTime?>(lastSeen),
      'isActive': serializer.toJson<bool>(isActive),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'referenceRssi': serializer.toJson<int?>(referenceRssi),
      'proximityOptIn': serializer.toJson<bool>(proximityOptIn),
      'partnerOptInSeen': serializer.toJson<bool?>(partnerOptInSeen),
      'partnerOptInSeenAt': serializer.toJson<String?>(partnerOptInSeenAt),
      'partnerPlatform': serializer.toJson<String?>(partnerPlatform),
    };
  }

  PartnerDevice copyWith({
    int? deviceId,
    int? partnerId,
    String? deviceType,
    String? deviceIdentifier,
    Value<String?> deviceName = const Value.absent(),
    int? trustLevel,
    Value<DateTime?> lastSeen = const Value.absent(),
    bool? isActive,
    DateTime? createdAt,
    Value<int?> referenceRssi = const Value.absent(),
    bool? proximityOptIn,
    Value<bool?> partnerOptInSeen = const Value.absent(),
    Value<String?> partnerOptInSeenAt = const Value.absent(),
    Value<String?> partnerPlatform = const Value.absent(),
  }) => PartnerDevice(
    deviceId: deviceId ?? this.deviceId,
    partnerId: partnerId ?? this.partnerId,
    deviceType: deviceType ?? this.deviceType,
    deviceIdentifier: deviceIdentifier ?? this.deviceIdentifier,
    deviceName: deviceName.present ? deviceName.value : this.deviceName,
    trustLevel: trustLevel ?? this.trustLevel,
    lastSeen: lastSeen.present ? lastSeen.value : this.lastSeen,
    isActive: isActive ?? this.isActive,
    createdAt: createdAt ?? this.createdAt,
    referenceRssi: referenceRssi.present
        ? referenceRssi.value
        : this.referenceRssi,
    proximityOptIn: proximityOptIn ?? this.proximityOptIn,
    partnerOptInSeen: partnerOptInSeen.present
        ? partnerOptInSeen.value
        : this.partnerOptInSeen,
    partnerOptInSeenAt: partnerOptInSeenAt.present
        ? partnerOptInSeenAt.value
        : this.partnerOptInSeenAt,
    partnerPlatform: partnerPlatform.present
        ? partnerPlatform.value
        : this.partnerPlatform,
  );
  PartnerDevice copyWithCompanion(PartnerDevicesCompanion data) {
    return PartnerDevice(
      deviceId: data.deviceId.present ? data.deviceId.value : this.deviceId,
      partnerId: data.partnerId.present ? data.partnerId.value : this.partnerId,
      deviceType: data.deviceType.present
          ? data.deviceType.value
          : this.deviceType,
      deviceIdentifier: data.deviceIdentifier.present
          ? data.deviceIdentifier.value
          : this.deviceIdentifier,
      deviceName: data.deviceName.present
          ? data.deviceName.value
          : this.deviceName,
      trustLevel: data.trustLevel.present
          ? data.trustLevel.value
          : this.trustLevel,
      lastSeen: data.lastSeen.present ? data.lastSeen.value : this.lastSeen,
      isActive: data.isActive.present ? data.isActive.value : this.isActive,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      referenceRssi: data.referenceRssi.present
          ? data.referenceRssi.value
          : this.referenceRssi,
      proximityOptIn: data.proximityOptIn.present
          ? data.proximityOptIn.value
          : this.proximityOptIn,
      partnerOptInSeen: data.partnerOptInSeen.present
          ? data.partnerOptInSeen.value
          : this.partnerOptInSeen,
      partnerOptInSeenAt: data.partnerOptInSeenAt.present
          ? data.partnerOptInSeenAt.value
          : this.partnerOptInSeenAt,
      partnerPlatform: data.partnerPlatform.present
          ? data.partnerPlatform.value
          : this.partnerPlatform,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PartnerDevice(')
          ..write('deviceId: $deviceId, ')
          ..write('partnerId: $partnerId, ')
          ..write('deviceType: $deviceType, ')
          ..write('deviceIdentifier: $deviceIdentifier, ')
          ..write('deviceName: $deviceName, ')
          ..write('trustLevel: $trustLevel, ')
          ..write('lastSeen: $lastSeen, ')
          ..write('isActive: $isActive, ')
          ..write('createdAt: $createdAt, ')
          ..write('referenceRssi: $referenceRssi, ')
          ..write('proximityOptIn: $proximityOptIn, ')
          ..write('partnerOptInSeen: $partnerOptInSeen, ')
          ..write('partnerOptInSeenAt: $partnerOptInSeenAt, ')
          ..write('partnerPlatform: $partnerPlatform')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    deviceId,
    partnerId,
    deviceType,
    deviceIdentifier,
    deviceName,
    trustLevel,
    lastSeen,
    isActive,
    createdAt,
    referenceRssi,
    proximityOptIn,
    partnerOptInSeen,
    partnerOptInSeenAt,
    partnerPlatform,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PartnerDevice &&
          other.deviceId == this.deviceId &&
          other.partnerId == this.partnerId &&
          other.deviceType == this.deviceType &&
          other.deviceIdentifier == this.deviceIdentifier &&
          other.deviceName == this.deviceName &&
          other.trustLevel == this.trustLevel &&
          other.lastSeen == this.lastSeen &&
          other.isActive == this.isActive &&
          other.createdAt == this.createdAt &&
          other.referenceRssi == this.referenceRssi &&
          other.proximityOptIn == this.proximityOptIn &&
          other.partnerOptInSeen == this.partnerOptInSeen &&
          other.partnerOptInSeenAt == this.partnerOptInSeenAt &&
          other.partnerPlatform == this.partnerPlatform);
}

class PartnerDevicesCompanion extends UpdateCompanion<PartnerDevice> {
  final Value<int> deviceId;
  final Value<int> partnerId;
  final Value<String> deviceType;
  final Value<String> deviceIdentifier;
  final Value<String?> deviceName;
  final Value<int> trustLevel;
  final Value<DateTime?> lastSeen;
  final Value<bool> isActive;
  final Value<DateTime> createdAt;
  final Value<int?> referenceRssi;
  final Value<bool> proximityOptIn;
  final Value<bool?> partnerOptInSeen;
  final Value<String?> partnerOptInSeenAt;
  final Value<String?> partnerPlatform;
  const PartnerDevicesCompanion({
    this.deviceId = const Value.absent(),
    this.partnerId = const Value.absent(),
    this.deviceType = const Value.absent(),
    this.deviceIdentifier = const Value.absent(),
    this.deviceName = const Value.absent(),
    this.trustLevel = const Value.absent(),
    this.lastSeen = const Value.absent(),
    this.isActive = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.referenceRssi = const Value.absent(),
    this.proximityOptIn = const Value.absent(),
    this.partnerOptInSeen = const Value.absent(),
    this.partnerOptInSeenAt = const Value.absent(),
    this.partnerPlatform = const Value.absent(),
  });
  PartnerDevicesCompanion.insert({
    this.deviceId = const Value.absent(),
    required int partnerId,
    required String deviceType,
    required String deviceIdentifier,
    this.deviceName = const Value.absent(),
    this.trustLevel = const Value.absent(),
    this.lastSeen = const Value.absent(),
    this.isActive = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.referenceRssi = const Value.absent(),
    this.proximityOptIn = const Value.absent(),
    this.partnerOptInSeen = const Value.absent(),
    this.partnerOptInSeenAt = const Value.absent(),
    this.partnerPlatform = const Value.absent(),
  }) : partnerId = Value(partnerId),
       deviceType = Value(deviceType),
       deviceIdentifier = Value(deviceIdentifier);
  static Insertable<PartnerDevice> custom({
    Expression<int>? deviceId,
    Expression<int>? partnerId,
    Expression<String>? deviceType,
    Expression<String>? deviceIdentifier,
    Expression<String>? deviceName,
    Expression<int>? trustLevel,
    Expression<DateTime>? lastSeen,
    Expression<bool>? isActive,
    Expression<DateTime>? createdAt,
    Expression<int>? referenceRssi,
    Expression<bool>? proximityOptIn,
    Expression<bool>? partnerOptInSeen,
    Expression<String>? partnerOptInSeenAt,
    Expression<String>? partnerPlatform,
  }) {
    return RawValuesInsertable({
      if (deviceId != null) 'device_id': deviceId,
      if (partnerId != null) 'partner_id': partnerId,
      if (deviceType != null) 'device_type': deviceType,
      if (deviceIdentifier != null) 'device_identifier': deviceIdentifier,
      if (deviceName != null) 'device_name': deviceName,
      if (trustLevel != null) 'trust_level': trustLevel,
      if (lastSeen != null) 'last_seen': lastSeen,
      if (isActive != null) 'is_active': isActive,
      if (createdAt != null) 'created_at': createdAt,
      if (referenceRssi != null) 'reference_rssi': referenceRssi,
      if (proximityOptIn != null) 'proximity_opt_in': proximityOptIn,
      if (partnerOptInSeen != null) 'partner_opt_in_seen': partnerOptInSeen,
      if (partnerOptInSeenAt != null)
        'partner_opt_in_seen_at': partnerOptInSeenAt,
      if (partnerPlatform != null) 'partner_platform': partnerPlatform,
    });
  }

  PartnerDevicesCompanion copyWith({
    Value<int>? deviceId,
    Value<int>? partnerId,
    Value<String>? deviceType,
    Value<String>? deviceIdentifier,
    Value<String?>? deviceName,
    Value<int>? trustLevel,
    Value<DateTime?>? lastSeen,
    Value<bool>? isActive,
    Value<DateTime>? createdAt,
    Value<int?>? referenceRssi,
    Value<bool>? proximityOptIn,
    Value<bool?>? partnerOptInSeen,
    Value<String?>? partnerOptInSeenAt,
    Value<String?>? partnerPlatform,
  }) {
    return PartnerDevicesCompanion(
      deviceId: deviceId ?? this.deviceId,
      partnerId: partnerId ?? this.partnerId,
      deviceType: deviceType ?? this.deviceType,
      deviceIdentifier: deviceIdentifier ?? this.deviceIdentifier,
      deviceName: deviceName ?? this.deviceName,
      trustLevel: trustLevel ?? this.trustLevel,
      lastSeen: lastSeen ?? this.lastSeen,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      referenceRssi: referenceRssi ?? this.referenceRssi,
      proximityOptIn: proximityOptIn ?? this.proximityOptIn,
      partnerOptInSeen: partnerOptInSeen ?? this.partnerOptInSeen,
      partnerOptInSeenAt: partnerOptInSeenAt ?? this.partnerOptInSeenAt,
      partnerPlatform: partnerPlatform ?? this.partnerPlatform,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (deviceId.present) {
      map['device_id'] = Variable<int>(deviceId.value);
    }
    if (partnerId.present) {
      map['partner_id'] = Variable<int>(partnerId.value);
    }
    if (deviceType.present) {
      map['device_type'] = Variable<String>(deviceType.value);
    }
    if (deviceIdentifier.present) {
      map['device_identifier'] = Variable<String>(deviceIdentifier.value);
    }
    if (deviceName.present) {
      map['device_name'] = Variable<String>(deviceName.value);
    }
    if (trustLevel.present) {
      map['trust_level'] = Variable<int>(trustLevel.value);
    }
    if (lastSeen.present) {
      map['last_seen'] = Variable<DateTime>(lastSeen.value);
    }
    if (isActive.present) {
      map['is_active'] = Variable<bool>(isActive.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (referenceRssi.present) {
      map['reference_rssi'] = Variable<int>(referenceRssi.value);
    }
    if (proximityOptIn.present) {
      map['proximity_opt_in'] = Variable<bool>(proximityOptIn.value);
    }
    if (partnerOptInSeen.present) {
      map['partner_opt_in_seen'] = Variable<bool>(partnerOptInSeen.value);
    }
    if (partnerOptInSeenAt.present) {
      map['partner_opt_in_seen_at'] = Variable<String>(
        partnerOptInSeenAt.value,
      );
    }
    if (partnerPlatform.present) {
      map['partner_platform'] = Variable<String>(partnerPlatform.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PartnerDevicesCompanion(')
          ..write('deviceId: $deviceId, ')
          ..write('partnerId: $partnerId, ')
          ..write('deviceType: $deviceType, ')
          ..write('deviceIdentifier: $deviceIdentifier, ')
          ..write('deviceName: $deviceName, ')
          ..write('trustLevel: $trustLevel, ')
          ..write('lastSeen: $lastSeen, ')
          ..write('isActive: $isActive, ')
          ..write('createdAt: $createdAt, ')
          ..write('referenceRssi: $referenceRssi, ')
          ..write('proximityOptIn: $proximityOptIn, ')
          ..write('partnerOptInSeen: $partnerOptInSeen, ')
          ..write('partnerOptInSeenAt: $partnerOptInSeenAt, ')
          ..write('partnerPlatform: $partnerPlatform')
          ..write(')'))
        .toString();
  }
}

class $PartnerRelationshipsTable extends PartnerRelationships
    with TableInfo<$PartnerRelationshipsTable, PartnerRelationship> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PartnerRelationshipsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _relationshipIdMeta = const VerificationMeta(
    'relationshipId',
  );
  @override
  late final GeneratedColumn<String> relationshipId = GeneratedColumn<String>(
    'relationship_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
    'user_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _partnerIdentifierMeta = const VerificationMeta(
    'partnerIdentifier',
  );
  @override
  late final GeneratedColumn<String> partnerIdentifier =
      GeneratedColumn<String>(
        'partner_identifier',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _relationshipNameMeta = const VerificationMeta(
    'relationshipName',
  );
  @override
  late final GeneratedColumn<String> relationshipName = GeneratedColumn<String>(
    'relationship_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _retentionOverrideMeta = const VerificationMeta(
    'retentionOverride',
  );
  @override
  late final GeneratedColumn<String> retentionOverride =
      GeneratedColumn<String>(
        'retention_override',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _isActiveMeta = const VerificationMeta(
    'isActive',
  );
  @override
  late final GeneratedColumn<bool> isActive = GeneratedColumn<bool>(
    'is_active',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_active" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  @override
  List<GeneratedColumn> get $columns => [
    relationshipId,
    userId,
    partnerIdentifier,
    relationshipName,
    retentionOverride,
    createdAt,
    isActive,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'partner_relationships';
  @override
  VerificationContext validateIntegrity(
    Insertable<PartnerRelationship> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('relationship_id')) {
      context.handle(
        _relationshipIdMeta,
        relationshipId.isAcceptableOrUnknown(
          data['relationship_id']!,
          _relationshipIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_relationshipIdMeta);
    }
    if (data.containsKey('user_id')) {
      context.handle(
        _userIdMeta,
        userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta),
      );
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('partner_identifier')) {
      context.handle(
        _partnerIdentifierMeta,
        partnerIdentifier.isAcceptableOrUnknown(
          data['partner_identifier']!,
          _partnerIdentifierMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_partnerIdentifierMeta);
    }
    if (data.containsKey('relationship_name')) {
      context.handle(
        _relationshipNameMeta,
        relationshipName.isAcceptableOrUnknown(
          data['relationship_name']!,
          _relationshipNameMeta,
        ),
      );
    }
    if (data.containsKey('retention_override')) {
      context.handle(
        _retentionOverrideMeta,
        retentionOverride.isAcceptableOrUnknown(
          data['retention_override']!,
          _retentionOverrideMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('is_active')) {
      context.handle(
        _isActiveMeta,
        isActive.isAcceptableOrUnknown(data['is_active']!, _isActiveMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {relationshipId};
  @override
  PartnerRelationship map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PartnerRelationship(
      relationshipId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}relationship_id'],
      )!,
      userId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_id'],
      )!,
      partnerIdentifier: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}partner_identifier'],
      )!,
      relationshipName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}relationship_name'],
      ),
      retentionOverride: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}retention_override'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      isActive: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_active'],
      )!,
    );
  }

  @override
  $PartnerRelationshipsTable createAlias(String alias) {
    return $PartnerRelationshipsTable(attachedDatabase, alias);
  }
}

class PartnerRelationship extends DataClass
    implements Insertable<PartnerRelationship> {
  final String relationshipId;
  final String userId;
  final String partnerIdentifier;
  final String? relationshipName;
  final String? retentionOverride;
  final DateTime createdAt;
  final bool isActive;
  const PartnerRelationship({
    required this.relationshipId,
    required this.userId,
    required this.partnerIdentifier,
    this.relationshipName,
    this.retentionOverride,
    required this.createdAt,
    required this.isActive,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['relationship_id'] = Variable<String>(relationshipId);
    map['user_id'] = Variable<String>(userId);
    map['partner_identifier'] = Variable<String>(partnerIdentifier);
    if (!nullToAbsent || relationshipName != null) {
      map['relationship_name'] = Variable<String>(relationshipName);
    }
    if (!nullToAbsent || retentionOverride != null) {
      map['retention_override'] = Variable<String>(retentionOverride);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['is_active'] = Variable<bool>(isActive);
    return map;
  }

  PartnerRelationshipsCompanion toCompanion(bool nullToAbsent) {
    return PartnerRelationshipsCompanion(
      relationshipId: Value(relationshipId),
      userId: Value(userId),
      partnerIdentifier: Value(partnerIdentifier),
      relationshipName: relationshipName == null && nullToAbsent
          ? const Value.absent()
          : Value(relationshipName),
      retentionOverride: retentionOverride == null && nullToAbsent
          ? const Value.absent()
          : Value(retentionOverride),
      createdAt: Value(createdAt),
      isActive: Value(isActive),
    );
  }

  factory PartnerRelationship.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PartnerRelationship(
      relationshipId: serializer.fromJson<String>(json['relationshipId']),
      userId: serializer.fromJson<String>(json['userId']),
      partnerIdentifier: serializer.fromJson<String>(json['partnerIdentifier']),
      relationshipName: serializer.fromJson<String?>(json['relationshipName']),
      retentionOverride: serializer.fromJson<String?>(
        json['retentionOverride'],
      ),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      isActive: serializer.fromJson<bool>(json['isActive']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'relationshipId': serializer.toJson<String>(relationshipId),
      'userId': serializer.toJson<String>(userId),
      'partnerIdentifier': serializer.toJson<String>(partnerIdentifier),
      'relationshipName': serializer.toJson<String?>(relationshipName),
      'retentionOverride': serializer.toJson<String?>(retentionOverride),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'isActive': serializer.toJson<bool>(isActive),
    };
  }

  PartnerRelationship copyWith({
    String? relationshipId,
    String? userId,
    String? partnerIdentifier,
    Value<String?> relationshipName = const Value.absent(),
    Value<String?> retentionOverride = const Value.absent(),
    DateTime? createdAt,
    bool? isActive,
  }) => PartnerRelationship(
    relationshipId: relationshipId ?? this.relationshipId,
    userId: userId ?? this.userId,
    partnerIdentifier: partnerIdentifier ?? this.partnerIdentifier,
    relationshipName: relationshipName.present
        ? relationshipName.value
        : this.relationshipName,
    retentionOverride: retentionOverride.present
        ? retentionOverride.value
        : this.retentionOverride,
    createdAt: createdAt ?? this.createdAt,
    isActive: isActive ?? this.isActive,
  );
  PartnerRelationship copyWithCompanion(PartnerRelationshipsCompanion data) {
    return PartnerRelationship(
      relationshipId: data.relationshipId.present
          ? data.relationshipId.value
          : this.relationshipId,
      userId: data.userId.present ? data.userId.value : this.userId,
      partnerIdentifier: data.partnerIdentifier.present
          ? data.partnerIdentifier.value
          : this.partnerIdentifier,
      relationshipName: data.relationshipName.present
          ? data.relationshipName.value
          : this.relationshipName,
      retentionOverride: data.retentionOverride.present
          ? data.retentionOverride.value
          : this.retentionOverride,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      isActive: data.isActive.present ? data.isActive.value : this.isActive,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PartnerRelationship(')
          ..write('relationshipId: $relationshipId, ')
          ..write('userId: $userId, ')
          ..write('partnerIdentifier: $partnerIdentifier, ')
          ..write('relationshipName: $relationshipName, ')
          ..write('retentionOverride: $retentionOverride, ')
          ..write('createdAt: $createdAt, ')
          ..write('isActive: $isActive')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    relationshipId,
    userId,
    partnerIdentifier,
    relationshipName,
    retentionOverride,
    createdAt,
    isActive,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PartnerRelationship &&
          other.relationshipId == this.relationshipId &&
          other.userId == this.userId &&
          other.partnerIdentifier == this.partnerIdentifier &&
          other.relationshipName == this.relationshipName &&
          other.retentionOverride == this.retentionOverride &&
          other.createdAt == this.createdAt &&
          other.isActive == this.isActive);
}

class PartnerRelationshipsCompanion
    extends UpdateCompanion<PartnerRelationship> {
  final Value<String> relationshipId;
  final Value<String> userId;
  final Value<String> partnerIdentifier;
  final Value<String?> relationshipName;
  final Value<String?> retentionOverride;
  final Value<DateTime> createdAt;
  final Value<bool> isActive;
  final Value<int> rowid;
  const PartnerRelationshipsCompanion({
    this.relationshipId = const Value.absent(),
    this.userId = const Value.absent(),
    this.partnerIdentifier = const Value.absent(),
    this.relationshipName = const Value.absent(),
    this.retentionOverride = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.isActive = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PartnerRelationshipsCompanion.insert({
    required String relationshipId,
    required String userId,
    required String partnerIdentifier,
    this.relationshipName = const Value.absent(),
    this.retentionOverride = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.isActive = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : relationshipId = Value(relationshipId),
       userId = Value(userId),
       partnerIdentifier = Value(partnerIdentifier);
  static Insertable<PartnerRelationship> custom({
    Expression<String>? relationshipId,
    Expression<String>? userId,
    Expression<String>? partnerIdentifier,
    Expression<String>? relationshipName,
    Expression<String>? retentionOverride,
    Expression<DateTime>? createdAt,
    Expression<bool>? isActive,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (relationshipId != null) 'relationship_id': relationshipId,
      if (userId != null) 'user_id': userId,
      if (partnerIdentifier != null) 'partner_identifier': partnerIdentifier,
      if (relationshipName != null) 'relationship_name': relationshipName,
      if (retentionOverride != null) 'retention_override': retentionOverride,
      if (createdAt != null) 'created_at': createdAt,
      if (isActive != null) 'is_active': isActive,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PartnerRelationshipsCompanion copyWith({
    Value<String>? relationshipId,
    Value<String>? userId,
    Value<String>? partnerIdentifier,
    Value<String?>? relationshipName,
    Value<String?>? retentionOverride,
    Value<DateTime>? createdAt,
    Value<bool>? isActive,
    Value<int>? rowid,
  }) {
    return PartnerRelationshipsCompanion(
      relationshipId: relationshipId ?? this.relationshipId,
      userId: userId ?? this.userId,
      partnerIdentifier: partnerIdentifier ?? this.partnerIdentifier,
      relationshipName: relationshipName ?? this.relationshipName,
      retentionOverride: retentionOverride ?? this.retentionOverride,
      createdAt: createdAt ?? this.createdAt,
      isActive: isActive ?? this.isActive,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (relationshipId.present) {
      map['relationship_id'] = Variable<String>(relationshipId.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (partnerIdentifier.present) {
      map['partner_identifier'] = Variable<String>(partnerIdentifier.value);
    }
    if (relationshipName.present) {
      map['relationship_name'] = Variable<String>(relationshipName.value);
    }
    if (retentionOverride.present) {
      map['retention_override'] = Variable<String>(retentionOverride.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (isActive.present) {
      map['is_active'] = Variable<bool>(isActive.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PartnerRelationshipsCompanion(')
          ..write('relationshipId: $relationshipId, ')
          ..write('userId: $userId, ')
          ..write('partnerIdentifier: $partnerIdentifier, ')
          ..write('relationshipName: $relationshipName, ')
          ..write('retentionOverride: $retentionOverride, ')
          ..write('createdAt: $createdAt, ')
          ..write('isActive: $isActive, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SessionFollowupDataTableTable extends SessionFollowupDataTable
    with TableInfo<$SessionFollowupDataTableTable, SessionFollowupData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SessionFollowupDataTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _followupIdMeta = const VerificationMeta(
    'followupId',
  );
  @override
  late final GeneratedColumn<String> followupId = GeneratedColumn<String>(
    'followup_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sessionIdMeta = const VerificationMeta(
    'sessionId',
  );
  @override
  late final GeneratedColumn<String> sessionId = GeneratedColumn<String>(
    'session_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _afternoonAfterDataMeta =
      const VerificationMeta('afternoonAfterData');
  @override
  late final GeneratedColumn<String> afternoonAfterData =
      GeneratedColumn<String>(
        'afternoon_after_data',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _severityDataMeta = const VerificationMeta(
    'severityData',
  );
  @override
  late final GeneratedColumn<String> severityData = GeneratedColumn<String>(
    'severity_data',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    followupId,
    sessionId,
    afternoonAfterData,
    severityData,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'session_followup_data_table';
  @override
  VerificationContext validateIntegrity(
    Insertable<SessionFollowupData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('followup_id')) {
      context.handle(
        _followupIdMeta,
        followupId.isAcceptableOrUnknown(data['followup_id']!, _followupIdMeta),
      );
    } else if (isInserting) {
      context.missing(_followupIdMeta);
    }
    if (data.containsKey('session_id')) {
      context.handle(
        _sessionIdMeta,
        sessionId.isAcceptableOrUnknown(data['session_id']!, _sessionIdMeta),
      );
    } else if (isInserting) {
      context.missing(_sessionIdMeta);
    }
    if (data.containsKey('afternoon_after_data')) {
      context.handle(
        _afternoonAfterDataMeta,
        afternoonAfterData.isAcceptableOrUnknown(
          data['afternoon_after_data']!,
          _afternoonAfterDataMeta,
        ),
      );
    }
    if (data.containsKey('severity_data')) {
      context.handle(
        _severityDataMeta,
        severityData.isAcceptableOrUnknown(
          data['severity_data']!,
          _severityDataMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {followupId};
  @override
  SessionFollowupData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SessionFollowupData(
      followupId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}followup_id'],
      )!,
      sessionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}session_id'],
      )!,
      afternoonAfterData: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}afternoon_after_data'],
      ),
      severityData: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}severity_data'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $SessionFollowupDataTableTable createAlias(String alias) {
    return $SessionFollowupDataTableTable(attachedDatabase, alias);
  }
}

class SessionFollowupData extends DataClass
    implements Insertable<SessionFollowupData> {
  final String followupId;
  final String sessionId;
  final String? afternoonAfterData;
  final String? severityData;
  final DateTime createdAt;
  const SessionFollowupData({
    required this.followupId,
    required this.sessionId,
    this.afternoonAfterData,
    this.severityData,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['followup_id'] = Variable<String>(followupId);
    map['session_id'] = Variable<String>(sessionId);
    if (!nullToAbsent || afternoonAfterData != null) {
      map['afternoon_after_data'] = Variable<String>(afternoonAfterData);
    }
    if (!nullToAbsent || severityData != null) {
      map['severity_data'] = Variable<String>(severityData);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  SessionFollowupDataTableCompanion toCompanion(bool nullToAbsent) {
    return SessionFollowupDataTableCompanion(
      followupId: Value(followupId),
      sessionId: Value(sessionId),
      afternoonAfterData: afternoonAfterData == null && nullToAbsent
          ? const Value.absent()
          : Value(afternoonAfterData),
      severityData: severityData == null && nullToAbsent
          ? const Value.absent()
          : Value(severityData),
      createdAt: Value(createdAt),
    );
  }

  factory SessionFollowupData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SessionFollowupData(
      followupId: serializer.fromJson<String>(json['followupId']),
      sessionId: serializer.fromJson<String>(json['sessionId']),
      afternoonAfterData: serializer.fromJson<String?>(
        json['afternoonAfterData'],
      ),
      severityData: serializer.fromJson<String?>(json['severityData']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'followupId': serializer.toJson<String>(followupId),
      'sessionId': serializer.toJson<String>(sessionId),
      'afternoonAfterData': serializer.toJson<String?>(afternoonAfterData),
      'severityData': serializer.toJson<String?>(severityData),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  SessionFollowupData copyWith({
    String? followupId,
    String? sessionId,
    Value<String?> afternoonAfterData = const Value.absent(),
    Value<String?> severityData = const Value.absent(),
    DateTime? createdAt,
  }) => SessionFollowupData(
    followupId: followupId ?? this.followupId,
    sessionId: sessionId ?? this.sessionId,
    afternoonAfterData: afternoonAfterData.present
        ? afternoonAfterData.value
        : this.afternoonAfterData,
    severityData: severityData.present ? severityData.value : this.severityData,
    createdAt: createdAt ?? this.createdAt,
  );
  SessionFollowupData copyWithCompanion(
    SessionFollowupDataTableCompanion data,
  ) {
    return SessionFollowupData(
      followupId: data.followupId.present
          ? data.followupId.value
          : this.followupId,
      sessionId: data.sessionId.present ? data.sessionId.value : this.sessionId,
      afternoonAfterData: data.afternoonAfterData.present
          ? data.afternoonAfterData.value
          : this.afternoonAfterData,
      severityData: data.severityData.present
          ? data.severityData.value
          : this.severityData,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SessionFollowupData(')
          ..write('followupId: $followupId, ')
          ..write('sessionId: $sessionId, ')
          ..write('afternoonAfterData: $afternoonAfterData, ')
          ..write('severityData: $severityData, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    followupId,
    sessionId,
    afternoonAfterData,
    severityData,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SessionFollowupData &&
          other.followupId == this.followupId &&
          other.sessionId == this.sessionId &&
          other.afternoonAfterData == this.afternoonAfterData &&
          other.severityData == this.severityData &&
          other.createdAt == this.createdAt);
}

class SessionFollowupDataTableCompanion
    extends UpdateCompanion<SessionFollowupData> {
  final Value<String> followupId;
  final Value<String> sessionId;
  final Value<String?> afternoonAfterData;
  final Value<String?> severityData;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const SessionFollowupDataTableCompanion({
    this.followupId = const Value.absent(),
    this.sessionId = const Value.absent(),
    this.afternoonAfterData = const Value.absent(),
    this.severityData = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SessionFollowupDataTableCompanion.insert({
    required String followupId,
    required String sessionId,
    this.afternoonAfterData = const Value.absent(),
    this.severityData = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : followupId = Value(followupId),
       sessionId = Value(sessionId);
  static Insertable<SessionFollowupData> custom({
    Expression<String>? followupId,
    Expression<String>? sessionId,
    Expression<String>? afternoonAfterData,
    Expression<String>? severityData,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (followupId != null) 'followup_id': followupId,
      if (sessionId != null) 'session_id': sessionId,
      if (afternoonAfterData != null)
        'afternoon_after_data': afternoonAfterData,
      if (severityData != null) 'severity_data': severityData,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SessionFollowupDataTableCompanion copyWith({
    Value<String>? followupId,
    Value<String>? sessionId,
    Value<String?>? afternoonAfterData,
    Value<String?>? severityData,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return SessionFollowupDataTableCompanion(
      followupId: followupId ?? this.followupId,
      sessionId: sessionId ?? this.sessionId,
      afternoonAfterData: afternoonAfterData ?? this.afternoonAfterData,
      severityData: severityData ?? this.severityData,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (followupId.present) {
      map['followup_id'] = Variable<String>(followupId.value);
    }
    if (sessionId.present) {
      map['session_id'] = Variable<String>(sessionId.value);
    }
    if (afternoonAfterData.present) {
      map['afternoon_after_data'] = Variable<String>(afternoonAfterData.value);
    }
    if (severityData.present) {
      map['severity_data'] = Variable<String>(severityData.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SessionFollowupDataTableCompanion(')
          ..write('followupId: $followupId, ')
          ..write('sessionId: $sessionId, ')
          ..write('afternoonAfterData: $afternoonAfterData, ')
          ..write('severityData: $severityData, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $UserRetentionPreferencesTable extends UserRetentionPreferences
    with TableInfo<$UserRetentionPreferencesTable, UserRetentionPreference> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $UserRetentionPreferencesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
    'user_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _globalRetentionPolicyMeta =
      const VerificationMeta('globalRetentionPolicy');
  @override
  late final GeneratedColumn<String> globalRetentionPolicy =
      GeneratedColumn<String>(
        'global_retention_policy',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('delete_after_6_months'),
      );
  static const VerificationMeta _sessionMetadataRetentionMeta =
      const VerificationMeta('sessionMetadataRetention');
  @override
  late final GeneratedColumn<String> sessionMetadataRetention =
      GeneratedColumn<String>(
        'session_metadata_retention',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('same_as_global'),
      );
  static const VerificationMeta _safewordEventsRetentionMeta =
      const VerificationMeta('safewordEventsRetention');
  @override
  late final GeneratedColumn<String> safewordEventsRetention =
      GeneratedColumn<String>(
        'safeword_events_retention',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('same_as_global'),
      );
  static const VerificationMeta _audioRecordingsRetentionMeta =
      const VerificationMeta('audioRecordingsRetention');
  @override
  late final GeneratedColumn<String> audioRecordingsRetention =
      GeneratedColumn<String>(
        'audio_recordings_retention',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('delete_after_1_month'),
      );
  static const VerificationMeta _followupDataRetentionMeta =
      const VerificationMeta('followupDataRetention');
  @override
  late final GeneratedColumn<String> followupDataRetention =
      GeneratedColumn<String>(
        'followup_data_retention',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('same_as_global'),
      );
  static const VerificationMeta _analyticsDataRetentionMeta =
      const VerificationMeta('analyticsDataRetention');
  @override
  late final GeneratedColumn<String> analyticsDataRetention =
      GeneratedColumn<String>(
        'analytics_data_retention',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('delete_after_12_months'),
      );
  static const VerificationMeta _privacyAcknowledgmentsMeta =
      const VerificationMeta('privacyAcknowledgments');
  @override
  late final GeneratedColumn<String> privacyAcknowledgments =
      GeneratedColumn<String>(
        'privacy_acknowledgments',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _lastUpdatedMeta = const VerificationMeta(
    'lastUpdated',
  );
  @override
  late final GeneratedColumn<DateTime> lastUpdated = GeneratedColumn<DateTime>(
    'last_updated',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    userId,
    globalRetentionPolicy,
    sessionMetadataRetention,
    safewordEventsRetention,
    audioRecordingsRetention,
    followupDataRetention,
    analyticsDataRetention,
    privacyAcknowledgments,
    lastUpdated,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'user_retention_preferences';
  @override
  VerificationContext validateIntegrity(
    Insertable<UserRetentionPreference> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('user_id')) {
      context.handle(
        _userIdMeta,
        userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta),
      );
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('global_retention_policy')) {
      context.handle(
        _globalRetentionPolicyMeta,
        globalRetentionPolicy.isAcceptableOrUnknown(
          data['global_retention_policy']!,
          _globalRetentionPolicyMeta,
        ),
      );
    }
    if (data.containsKey('session_metadata_retention')) {
      context.handle(
        _sessionMetadataRetentionMeta,
        sessionMetadataRetention.isAcceptableOrUnknown(
          data['session_metadata_retention']!,
          _sessionMetadataRetentionMeta,
        ),
      );
    }
    if (data.containsKey('safeword_events_retention')) {
      context.handle(
        _safewordEventsRetentionMeta,
        safewordEventsRetention.isAcceptableOrUnknown(
          data['safeword_events_retention']!,
          _safewordEventsRetentionMeta,
        ),
      );
    }
    if (data.containsKey('audio_recordings_retention')) {
      context.handle(
        _audioRecordingsRetentionMeta,
        audioRecordingsRetention.isAcceptableOrUnknown(
          data['audio_recordings_retention']!,
          _audioRecordingsRetentionMeta,
        ),
      );
    }
    if (data.containsKey('followup_data_retention')) {
      context.handle(
        _followupDataRetentionMeta,
        followupDataRetention.isAcceptableOrUnknown(
          data['followup_data_retention']!,
          _followupDataRetentionMeta,
        ),
      );
    }
    if (data.containsKey('analytics_data_retention')) {
      context.handle(
        _analyticsDataRetentionMeta,
        analyticsDataRetention.isAcceptableOrUnknown(
          data['analytics_data_retention']!,
          _analyticsDataRetentionMeta,
        ),
      );
    }
    if (data.containsKey('privacy_acknowledgments')) {
      context.handle(
        _privacyAcknowledgmentsMeta,
        privacyAcknowledgments.isAcceptableOrUnknown(
          data['privacy_acknowledgments']!,
          _privacyAcknowledgmentsMeta,
        ),
      );
    }
    if (data.containsKey('last_updated')) {
      context.handle(
        _lastUpdatedMeta,
        lastUpdated.isAcceptableOrUnknown(
          data['last_updated']!,
          _lastUpdatedMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {userId};
  @override
  UserRetentionPreference map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return UserRetentionPreference(
      userId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_id'],
      )!,
      globalRetentionPolicy: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}global_retention_policy'],
      )!,
      sessionMetadataRetention: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}session_metadata_retention'],
      )!,
      safewordEventsRetention: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}safeword_events_retention'],
      )!,
      audioRecordingsRetention: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}audio_recordings_retention'],
      )!,
      followupDataRetention: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}followup_data_retention'],
      )!,
      analyticsDataRetention: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}analytics_data_retention'],
      )!,
      privacyAcknowledgments: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}privacy_acknowledgments'],
      ),
      lastUpdated: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_updated'],
      )!,
    );
  }

  @override
  $UserRetentionPreferencesTable createAlias(String alias) {
    return $UserRetentionPreferencesTable(attachedDatabase, alias);
  }
}

class UserRetentionPreference extends DataClass
    implements Insertable<UserRetentionPreference> {
  final String userId;
  final String globalRetentionPolicy;
  final String sessionMetadataRetention;
  final String safewordEventsRetention;
  final String audioRecordingsRetention;
  final String followupDataRetention;
  final String analyticsDataRetention;
  final String? privacyAcknowledgments;
  final DateTime lastUpdated;
  const UserRetentionPreference({
    required this.userId,
    required this.globalRetentionPolicy,
    required this.sessionMetadataRetention,
    required this.safewordEventsRetention,
    required this.audioRecordingsRetention,
    required this.followupDataRetention,
    required this.analyticsDataRetention,
    this.privacyAcknowledgments,
    required this.lastUpdated,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['user_id'] = Variable<String>(userId);
    map['global_retention_policy'] = Variable<String>(globalRetentionPolicy);
    map['session_metadata_retention'] = Variable<String>(
      sessionMetadataRetention,
    );
    map['safeword_events_retention'] = Variable<String>(
      safewordEventsRetention,
    );
    map['audio_recordings_retention'] = Variable<String>(
      audioRecordingsRetention,
    );
    map['followup_data_retention'] = Variable<String>(followupDataRetention);
    map['analytics_data_retention'] = Variable<String>(analyticsDataRetention);
    if (!nullToAbsent || privacyAcknowledgments != null) {
      map['privacy_acknowledgments'] = Variable<String>(privacyAcknowledgments);
    }
    map['last_updated'] = Variable<DateTime>(lastUpdated);
    return map;
  }

  UserRetentionPreferencesCompanion toCompanion(bool nullToAbsent) {
    return UserRetentionPreferencesCompanion(
      userId: Value(userId),
      globalRetentionPolicy: Value(globalRetentionPolicy),
      sessionMetadataRetention: Value(sessionMetadataRetention),
      safewordEventsRetention: Value(safewordEventsRetention),
      audioRecordingsRetention: Value(audioRecordingsRetention),
      followupDataRetention: Value(followupDataRetention),
      analyticsDataRetention: Value(analyticsDataRetention),
      privacyAcknowledgments: privacyAcknowledgments == null && nullToAbsent
          ? const Value.absent()
          : Value(privacyAcknowledgments),
      lastUpdated: Value(lastUpdated),
    );
  }

  factory UserRetentionPreference.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return UserRetentionPreference(
      userId: serializer.fromJson<String>(json['userId']),
      globalRetentionPolicy: serializer.fromJson<String>(
        json['globalRetentionPolicy'],
      ),
      sessionMetadataRetention: serializer.fromJson<String>(
        json['sessionMetadataRetention'],
      ),
      safewordEventsRetention: serializer.fromJson<String>(
        json['safewordEventsRetention'],
      ),
      audioRecordingsRetention: serializer.fromJson<String>(
        json['audioRecordingsRetention'],
      ),
      followupDataRetention: serializer.fromJson<String>(
        json['followupDataRetention'],
      ),
      analyticsDataRetention: serializer.fromJson<String>(
        json['analyticsDataRetention'],
      ),
      privacyAcknowledgments: serializer.fromJson<String?>(
        json['privacyAcknowledgments'],
      ),
      lastUpdated: serializer.fromJson<DateTime>(json['lastUpdated']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'userId': serializer.toJson<String>(userId),
      'globalRetentionPolicy': serializer.toJson<String>(globalRetentionPolicy),
      'sessionMetadataRetention': serializer.toJson<String>(
        sessionMetadataRetention,
      ),
      'safewordEventsRetention': serializer.toJson<String>(
        safewordEventsRetention,
      ),
      'audioRecordingsRetention': serializer.toJson<String>(
        audioRecordingsRetention,
      ),
      'followupDataRetention': serializer.toJson<String>(followupDataRetention),
      'analyticsDataRetention': serializer.toJson<String>(
        analyticsDataRetention,
      ),
      'privacyAcknowledgments': serializer.toJson<String?>(
        privacyAcknowledgments,
      ),
      'lastUpdated': serializer.toJson<DateTime>(lastUpdated),
    };
  }

  UserRetentionPreference copyWith({
    String? userId,
    String? globalRetentionPolicy,
    String? sessionMetadataRetention,
    String? safewordEventsRetention,
    String? audioRecordingsRetention,
    String? followupDataRetention,
    String? analyticsDataRetention,
    Value<String?> privacyAcknowledgments = const Value.absent(),
    DateTime? lastUpdated,
  }) => UserRetentionPreference(
    userId: userId ?? this.userId,
    globalRetentionPolicy: globalRetentionPolicy ?? this.globalRetentionPolicy,
    sessionMetadataRetention:
        sessionMetadataRetention ?? this.sessionMetadataRetention,
    safewordEventsRetention:
        safewordEventsRetention ?? this.safewordEventsRetention,
    audioRecordingsRetention:
        audioRecordingsRetention ?? this.audioRecordingsRetention,
    followupDataRetention: followupDataRetention ?? this.followupDataRetention,
    analyticsDataRetention:
        analyticsDataRetention ?? this.analyticsDataRetention,
    privacyAcknowledgments: privacyAcknowledgments.present
        ? privacyAcknowledgments.value
        : this.privacyAcknowledgments,
    lastUpdated: lastUpdated ?? this.lastUpdated,
  );
  UserRetentionPreference copyWithCompanion(
    UserRetentionPreferencesCompanion data,
  ) {
    return UserRetentionPreference(
      userId: data.userId.present ? data.userId.value : this.userId,
      globalRetentionPolicy: data.globalRetentionPolicy.present
          ? data.globalRetentionPolicy.value
          : this.globalRetentionPolicy,
      sessionMetadataRetention: data.sessionMetadataRetention.present
          ? data.sessionMetadataRetention.value
          : this.sessionMetadataRetention,
      safewordEventsRetention: data.safewordEventsRetention.present
          ? data.safewordEventsRetention.value
          : this.safewordEventsRetention,
      audioRecordingsRetention: data.audioRecordingsRetention.present
          ? data.audioRecordingsRetention.value
          : this.audioRecordingsRetention,
      followupDataRetention: data.followupDataRetention.present
          ? data.followupDataRetention.value
          : this.followupDataRetention,
      analyticsDataRetention: data.analyticsDataRetention.present
          ? data.analyticsDataRetention.value
          : this.analyticsDataRetention,
      privacyAcknowledgments: data.privacyAcknowledgments.present
          ? data.privacyAcknowledgments.value
          : this.privacyAcknowledgments,
      lastUpdated: data.lastUpdated.present
          ? data.lastUpdated.value
          : this.lastUpdated,
    );
  }

  @override
  String toString() {
    return (StringBuffer('UserRetentionPreference(')
          ..write('userId: $userId, ')
          ..write('globalRetentionPolicy: $globalRetentionPolicy, ')
          ..write('sessionMetadataRetention: $sessionMetadataRetention, ')
          ..write('safewordEventsRetention: $safewordEventsRetention, ')
          ..write('audioRecordingsRetention: $audioRecordingsRetention, ')
          ..write('followupDataRetention: $followupDataRetention, ')
          ..write('analyticsDataRetention: $analyticsDataRetention, ')
          ..write('privacyAcknowledgments: $privacyAcknowledgments, ')
          ..write('lastUpdated: $lastUpdated')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    userId,
    globalRetentionPolicy,
    sessionMetadataRetention,
    safewordEventsRetention,
    audioRecordingsRetention,
    followupDataRetention,
    analyticsDataRetention,
    privacyAcknowledgments,
    lastUpdated,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is UserRetentionPreference &&
          other.userId == this.userId &&
          other.globalRetentionPolicy == this.globalRetentionPolicy &&
          other.sessionMetadataRetention == this.sessionMetadataRetention &&
          other.safewordEventsRetention == this.safewordEventsRetention &&
          other.audioRecordingsRetention == this.audioRecordingsRetention &&
          other.followupDataRetention == this.followupDataRetention &&
          other.analyticsDataRetention == this.analyticsDataRetention &&
          other.privacyAcknowledgments == this.privacyAcknowledgments &&
          other.lastUpdated == this.lastUpdated);
}

class UserRetentionPreferencesCompanion
    extends UpdateCompanion<UserRetentionPreference> {
  final Value<String> userId;
  final Value<String> globalRetentionPolicy;
  final Value<String> sessionMetadataRetention;
  final Value<String> safewordEventsRetention;
  final Value<String> audioRecordingsRetention;
  final Value<String> followupDataRetention;
  final Value<String> analyticsDataRetention;
  final Value<String?> privacyAcknowledgments;
  final Value<DateTime> lastUpdated;
  final Value<int> rowid;
  const UserRetentionPreferencesCompanion({
    this.userId = const Value.absent(),
    this.globalRetentionPolicy = const Value.absent(),
    this.sessionMetadataRetention = const Value.absent(),
    this.safewordEventsRetention = const Value.absent(),
    this.audioRecordingsRetention = const Value.absent(),
    this.followupDataRetention = const Value.absent(),
    this.analyticsDataRetention = const Value.absent(),
    this.privacyAcknowledgments = const Value.absent(),
    this.lastUpdated = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  UserRetentionPreferencesCompanion.insert({
    required String userId,
    this.globalRetentionPolicy = const Value.absent(),
    this.sessionMetadataRetention = const Value.absent(),
    this.safewordEventsRetention = const Value.absent(),
    this.audioRecordingsRetention = const Value.absent(),
    this.followupDataRetention = const Value.absent(),
    this.analyticsDataRetention = const Value.absent(),
    this.privacyAcknowledgments = const Value.absent(),
    this.lastUpdated = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : userId = Value(userId);
  static Insertable<UserRetentionPreference> custom({
    Expression<String>? userId,
    Expression<String>? globalRetentionPolicy,
    Expression<String>? sessionMetadataRetention,
    Expression<String>? safewordEventsRetention,
    Expression<String>? audioRecordingsRetention,
    Expression<String>? followupDataRetention,
    Expression<String>? analyticsDataRetention,
    Expression<String>? privacyAcknowledgments,
    Expression<DateTime>? lastUpdated,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (userId != null) 'user_id': userId,
      if (globalRetentionPolicy != null)
        'global_retention_policy': globalRetentionPolicy,
      if (sessionMetadataRetention != null)
        'session_metadata_retention': sessionMetadataRetention,
      if (safewordEventsRetention != null)
        'safeword_events_retention': safewordEventsRetention,
      if (audioRecordingsRetention != null)
        'audio_recordings_retention': audioRecordingsRetention,
      if (followupDataRetention != null)
        'followup_data_retention': followupDataRetention,
      if (analyticsDataRetention != null)
        'analytics_data_retention': analyticsDataRetention,
      if (privacyAcknowledgments != null)
        'privacy_acknowledgments': privacyAcknowledgments,
      if (lastUpdated != null) 'last_updated': lastUpdated,
      if (rowid != null) 'rowid': rowid,
    });
  }

  UserRetentionPreferencesCompanion copyWith({
    Value<String>? userId,
    Value<String>? globalRetentionPolicy,
    Value<String>? sessionMetadataRetention,
    Value<String>? safewordEventsRetention,
    Value<String>? audioRecordingsRetention,
    Value<String>? followupDataRetention,
    Value<String>? analyticsDataRetention,
    Value<String?>? privacyAcknowledgments,
    Value<DateTime>? lastUpdated,
    Value<int>? rowid,
  }) {
    return UserRetentionPreferencesCompanion(
      userId: userId ?? this.userId,
      globalRetentionPolicy:
          globalRetentionPolicy ?? this.globalRetentionPolicy,
      sessionMetadataRetention:
          sessionMetadataRetention ?? this.sessionMetadataRetention,
      safewordEventsRetention:
          safewordEventsRetention ?? this.safewordEventsRetention,
      audioRecordingsRetention:
          audioRecordingsRetention ?? this.audioRecordingsRetention,
      followupDataRetention:
          followupDataRetention ?? this.followupDataRetention,
      analyticsDataRetention:
          analyticsDataRetention ?? this.analyticsDataRetention,
      privacyAcknowledgments:
          privacyAcknowledgments ?? this.privacyAcknowledgments,
      lastUpdated: lastUpdated ?? this.lastUpdated,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (globalRetentionPolicy.present) {
      map['global_retention_policy'] = Variable<String>(
        globalRetentionPolicy.value,
      );
    }
    if (sessionMetadataRetention.present) {
      map['session_metadata_retention'] = Variable<String>(
        sessionMetadataRetention.value,
      );
    }
    if (safewordEventsRetention.present) {
      map['safeword_events_retention'] = Variable<String>(
        safewordEventsRetention.value,
      );
    }
    if (audioRecordingsRetention.present) {
      map['audio_recordings_retention'] = Variable<String>(
        audioRecordingsRetention.value,
      );
    }
    if (followupDataRetention.present) {
      map['followup_data_retention'] = Variable<String>(
        followupDataRetention.value,
      );
    }
    if (analyticsDataRetention.present) {
      map['analytics_data_retention'] = Variable<String>(
        analyticsDataRetention.value,
      );
    }
    if (privacyAcknowledgments.present) {
      map['privacy_acknowledgments'] = Variable<String>(
        privacyAcknowledgments.value,
      );
    }
    if (lastUpdated.present) {
      map['last_updated'] = Variable<DateTime>(lastUpdated.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('UserRetentionPreferencesCompanion(')
          ..write('userId: $userId, ')
          ..write('globalRetentionPolicy: $globalRetentionPolicy, ')
          ..write('sessionMetadataRetention: $sessionMetadataRetention, ')
          ..write('safewordEventsRetention: $safewordEventsRetention, ')
          ..write('audioRecordingsRetention: $audioRecordingsRetention, ')
          ..write('followupDataRetention: $followupDataRetention, ')
          ..write('analyticsDataRetention: $analyticsDataRetention, ')
          ..write('privacyAcknowledgments: $privacyAcknowledgments, ')
          ..write('lastUpdated: $lastUpdated, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PartnerConsentConfigsTable extends PartnerConsentConfigs
    with TableInfo<$PartnerConsentConfigsTable, PartnerConsentConfig> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PartnerConsentConfigsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _configIdMeta = const VerificationMeta(
    'configId',
  );
  @override
  late final GeneratedColumn<int> configId = GeneratedColumn<int>(
    'config_id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
    'user_id',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 8,
      maxTextLength: 64,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _partnerIdMeta = const VerificationMeta(
    'partnerId',
  );
  @override
  late final GeneratedColumn<int> partnerId = GeneratedColumn<int>(
    'partner_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _topicIdMeta = const VerificationMeta(
    'topicId',
  );
  @override
  late final GeneratedColumn<String> topicId = GeneratedColumn<String>(
    'topic_id',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 100,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _configDataMeta = const VerificationMeta(
    'configData',
  );
  @override
  late final GeneratedColumn<String> configData = GeneratedColumn<String>(
    'config_data',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _configSummaryMeta = const VerificationMeta(
    'configSummary',
  );
  @override
  late final GeneratedColumn<String> configSummary = GeneratedColumn<String>(
    'config_summary',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _completedAtMeta = const VerificationMeta(
    'completedAt',
  );
  @override
  late final GeneratedColumn<DateTime> completedAt = GeneratedColumn<DateTime>(
    'completed_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _scoreContributionMeta = const VerificationMeta(
    'scoreContribution',
  );
  @override
  late final GeneratedColumn<int> scoreContribution = GeneratedColumn<int>(
    'score_contribution',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _versionMeta = const VerificationMeta(
    'version',
  );
  @override
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
    'version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _topicVersionMeta = const VerificationMeta(
    'topicVersion',
  );
  @override
  late final GeneratedColumn<String> topicVersion = GeneratedColumn<String>(
    'topic_version',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(maxTextLength: 20),
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('1.0'),
  );
  static const VerificationMeta _refreshIntervalDaysMeta =
      const VerificationMeta('refreshIntervalDays');
  @override
  late final GeneratedColumn<int> refreshIntervalDays = GeneratedColumn<int>(
    'refresh_interval_days',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isRequiredMeta = const VerificationMeta(
    'isRequired',
  );
  @override
  late final GeneratedColumn<bool> isRequired = GeneratedColumn<bool>(
    'is_required',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_required" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _displayOrderMeta = const VerificationMeta(
    'displayOrder',
  );
  @override
  late final GeneratedColumn<int> displayOrder = GeneratedColumn<int>(
    'display_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(100),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    configId,
    userId,
    partnerId,
    topicId,
    configData,
    configSummary,
    completedAt,
    scoreContribution,
    version,
    topicVersion,
    refreshIntervalDays,
    isRequired,
    displayOrder,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'partner_consent_configs';
  @override
  VerificationContext validateIntegrity(
    Insertable<PartnerConsentConfig> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('config_id')) {
      context.handle(
        _configIdMeta,
        configId.isAcceptableOrUnknown(data['config_id']!, _configIdMeta),
      );
    }
    if (data.containsKey('user_id')) {
      context.handle(
        _userIdMeta,
        userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta),
      );
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('partner_id')) {
      context.handle(
        _partnerIdMeta,
        partnerId.isAcceptableOrUnknown(data['partner_id']!, _partnerIdMeta),
      );
    } else if (isInserting) {
      context.missing(_partnerIdMeta);
    }
    if (data.containsKey('topic_id')) {
      context.handle(
        _topicIdMeta,
        topicId.isAcceptableOrUnknown(data['topic_id']!, _topicIdMeta),
      );
    } else if (isInserting) {
      context.missing(_topicIdMeta);
    }
    if (data.containsKey('config_data')) {
      context.handle(
        _configDataMeta,
        configData.isAcceptableOrUnknown(data['config_data']!, _configDataMeta),
      );
    } else if (isInserting) {
      context.missing(_configDataMeta);
    }
    if (data.containsKey('config_summary')) {
      context.handle(
        _configSummaryMeta,
        configSummary.isAcceptableOrUnknown(
          data['config_summary']!,
          _configSummaryMeta,
        ),
      );
    }
    if (data.containsKey('completed_at')) {
      context.handle(
        _completedAtMeta,
        completedAt.isAcceptableOrUnknown(
          data['completed_at']!,
          _completedAtMeta,
        ),
      );
    }
    if (data.containsKey('score_contribution')) {
      context.handle(
        _scoreContributionMeta,
        scoreContribution.isAcceptableOrUnknown(
          data['score_contribution']!,
          _scoreContributionMeta,
        ),
      );
    }
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    }
    if (data.containsKey('topic_version')) {
      context.handle(
        _topicVersionMeta,
        topicVersion.isAcceptableOrUnknown(
          data['topic_version']!,
          _topicVersionMeta,
        ),
      );
    }
    if (data.containsKey('refresh_interval_days')) {
      context.handle(
        _refreshIntervalDaysMeta,
        refreshIntervalDays.isAcceptableOrUnknown(
          data['refresh_interval_days']!,
          _refreshIntervalDaysMeta,
        ),
      );
    }
    if (data.containsKey('is_required')) {
      context.handle(
        _isRequiredMeta,
        isRequired.isAcceptableOrUnknown(data['is_required']!, _isRequiredMeta),
      );
    }
    if (data.containsKey('display_order')) {
      context.handle(
        _displayOrderMeta,
        displayOrder.isAcceptableOrUnknown(
          data['display_order']!,
          _displayOrderMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {configId};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {userId, partnerId, topicId},
  ];
  @override
  PartnerConsentConfig map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PartnerConsentConfig(
      configId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}config_id'],
      )!,
      userId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_id'],
      )!,
      partnerId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}partner_id'],
      )!,
      topicId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}topic_id'],
      )!,
      configData: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}config_data'],
      )!,
      configSummary: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}config_summary'],
      ),
      completedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}completed_at'],
      ),
      scoreContribution: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}score_contribution'],
      )!,
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}version'],
      )!,
      topicVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}topic_version'],
      )!,
      refreshIntervalDays: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}refresh_interval_days'],
      ),
      isRequired: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_required'],
      )!,
      displayOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}display_order'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $PartnerConsentConfigsTable createAlias(String alias) {
    return $PartnerConsentConfigsTable(attachedDatabase, alias);
  }
}

class PartnerConsentConfig extends DataClass
    implements Insertable<PartnerConsentConfig> {
  final int configId;
  final String userId;
  final int partnerId;
  final String topicId;
  final String configData;
  final String? configSummary;
  final DateTime? completedAt;
  final int scoreContribution;
  final int version;
  final String topicVersion;
  final int? refreshIntervalDays;
  final bool isRequired;
  final int displayOrder;
  final DateTime createdAt;
  final DateTime updatedAt;
  const PartnerConsentConfig({
    required this.configId,
    required this.userId,
    required this.partnerId,
    required this.topicId,
    required this.configData,
    this.configSummary,
    this.completedAt,
    required this.scoreContribution,
    required this.version,
    required this.topicVersion,
    this.refreshIntervalDays,
    required this.isRequired,
    required this.displayOrder,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['config_id'] = Variable<int>(configId);
    map['user_id'] = Variable<String>(userId);
    map['partner_id'] = Variable<int>(partnerId);
    map['topic_id'] = Variable<String>(topicId);
    map['config_data'] = Variable<String>(configData);
    if (!nullToAbsent || configSummary != null) {
      map['config_summary'] = Variable<String>(configSummary);
    }
    if (!nullToAbsent || completedAt != null) {
      map['completed_at'] = Variable<DateTime>(completedAt);
    }
    map['score_contribution'] = Variable<int>(scoreContribution);
    map['version'] = Variable<int>(version);
    map['topic_version'] = Variable<String>(topicVersion);
    if (!nullToAbsent || refreshIntervalDays != null) {
      map['refresh_interval_days'] = Variable<int>(refreshIntervalDays);
    }
    map['is_required'] = Variable<bool>(isRequired);
    map['display_order'] = Variable<int>(displayOrder);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  PartnerConsentConfigsCompanion toCompanion(bool nullToAbsent) {
    return PartnerConsentConfigsCompanion(
      configId: Value(configId),
      userId: Value(userId),
      partnerId: Value(partnerId),
      topicId: Value(topicId),
      configData: Value(configData),
      configSummary: configSummary == null && nullToAbsent
          ? const Value.absent()
          : Value(configSummary),
      completedAt: completedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(completedAt),
      scoreContribution: Value(scoreContribution),
      version: Value(version),
      topicVersion: Value(topicVersion),
      refreshIntervalDays: refreshIntervalDays == null && nullToAbsent
          ? const Value.absent()
          : Value(refreshIntervalDays),
      isRequired: Value(isRequired),
      displayOrder: Value(displayOrder),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory PartnerConsentConfig.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PartnerConsentConfig(
      configId: serializer.fromJson<int>(json['configId']),
      userId: serializer.fromJson<String>(json['userId']),
      partnerId: serializer.fromJson<int>(json['partnerId']),
      topicId: serializer.fromJson<String>(json['topicId']),
      configData: serializer.fromJson<String>(json['configData']),
      configSummary: serializer.fromJson<String?>(json['configSummary']),
      completedAt: serializer.fromJson<DateTime?>(json['completedAt']),
      scoreContribution: serializer.fromJson<int>(json['scoreContribution']),
      version: serializer.fromJson<int>(json['version']),
      topicVersion: serializer.fromJson<String>(json['topicVersion']),
      refreshIntervalDays: serializer.fromJson<int?>(
        json['refreshIntervalDays'],
      ),
      isRequired: serializer.fromJson<bool>(json['isRequired']),
      displayOrder: serializer.fromJson<int>(json['displayOrder']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'configId': serializer.toJson<int>(configId),
      'userId': serializer.toJson<String>(userId),
      'partnerId': serializer.toJson<int>(partnerId),
      'topicId': serializer.toJson<String>(topicId),
      'configData': serializer.toJson<String>(configData),
      'configSummary': serializer.toJson<String?>(configSummary),
      'completedAt': serializer.toJson<DateTime?>(completedAt),
      'scoreContribution': serializer.toJson<int>(scoreContribution),
      'version': serializer.toJson<int>(version),
      'topicVersion': serializer.toJson<String>(topicVersion),
      'refreshIntervalDays': serializer.toJson<int?>(refreshIntervalDays),
      'isRequired': serializer.toJson<bool>(isRequired),
      'displayOrder': serializer.toJson<int>(displayOrder),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  PartnerConsentConfig copyWith({
    int? configId,
    String? userId,
    int? partnerId,
    String? topicId,
    String? configData,
    Value<String?> configSummary = const Value.absent(),
    Value<DateTime?> completedAt = const Value.absent(),
    int? scoreContribution,
    int? version,
    String? topicVersion,
    Value<int?> refreshIntervalDays = const Value.absent(),
    bool? isRequired,
    int? displayOrder,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => PartnerConsentConfig(
    configId: configId ?? this.configId,
    userId: userId ?? this.userId,
    partnerId: partnerId ?? this.partnerId,
    topicId: topicId ?? this.topicId,
    configData: configData ?? this.configData,
    configSummary: configSummary.present
        ? configSummary.value
        : this.configSummary,
    completedAt: completedAt.present ? completedAt.value : this.completedAt,
    scoreContribution: scoreContribution ?? this.scoreContribution,
    version: version ?? this.version,
    topicVersion: topicVersion ?? this.topicVersion,
    refreshIntervalDays: refreshIntervalDays.present
        ? refreshIntervalDays.value
        : this.refreshIntervalDays,
    isRequired: isRequired ?? this.isRequired,
    displayOrder: displayOrder ?? this.displayOrder,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  PartnerConsentConfig copyWithCompanion(PartnerConsentConfigsCompanion data) {
    return PartnerConsentConfig(
      configId: data.configId.present ? data.configId.value : this.configId,
      userId: data.userId.present ? data.userId.value : this.userId,
      partnerId: data.partnerId.present ? data.partnerId.value : this.partnerId,
      topicId: data.topicId.present ? data.topicId.value : this.topicId,
      configData: data.configData.present
          ? data.configData.value
          : this.configData,
      configSummary: data.configSummary.present
          ? data.configSummary.value
          : this.configSummary,
      completedAt: data.completedAt.present
          ? data.completedAt.value
          : this.completedAt,
      scoreContribution: data.scoreContribution.present
          ? data.scoreContribution.value
          : this.scoreContribution,
      version: data.version.present ? data.version.value : this.version,
      topicVersion: data.topicVersion.present
          ? data.topicVersion.value
          : this.topicVersion,
      refreshIntervalDays: data.refreshIntervalDays.present
          ? data.refreshIntervalDays.value
          : this.refreshIntervalDays,
      isRequired: data.isRequired.present
          ? data.isRequired.value
          : this.isRequired,
      displayOrder: data.displayOrder.present
          ? data.displayOrder.value
          : this.displayOrder,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PartnerConsentConfig(')
          ..write('configId: $configId, ')
          ..write('userId: $userId, ')
          ..write('partnerId: $partnerId, ')
          ..write('topicId: $topicId, ')
          ..write('configData: $configData, ')
          ..write('configSummary: $configSummary, ')
          ..write('completedAt: $completedAt, ')
          ..write('scoreContribution: $scoreContribution, ')
          ..write('version: $version, ')
          ..write('topicVersion: $topicVersion, ')
          ..write('refreshIntervalDays: $refreshIntervalDays, ')
          ..write('isRequired: $isRequired, ')
          ..write('displayOrder: $displayOrder, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    configId,
    userId,
    partnerId,
    topicId,
    configData,
    configSummary,
    completedAt,
    scoreContribution,
    version,
    topicVersion,
    refreshIntervalDays,
    isRequired,
    displayOrder,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PartnerConsentConfig &&
          other.configId == this.configId &&
          other.userId == this.userId &&
          other.partnerId == this.partnerId &&
          other.topicId == this.topicId &&
          other.configData == this.configData &&
          other.configSummary == this.configSummary &&
          other.completedAt == this.completedAt &&
          other.scoreContribution == this.scoreContribution &&
          other.version == this.version &&
          other.topicVersion == this.topicVersion &&
          other.refreshIntervalDays == this.refreshIntervalDays &&
          other.isRequired == this.isRequired &&
          other.displayOrder == this.displayOrder &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class PartnerConsentConfigsCompanion
    extends UpdateCompanion<PartnerConsentConfig> {
  final Value<int> configId;
  final Value<String> userId;
  final Value<int> partnerId;
  final Value<String> topicId;
  final Value<String> configData;
  final Value<String?> configSummary;
  final Value<DateTime?> completedAt;
  final Value<int> scoreContribution;
  final Value<int> version;
  final Value<String> topicVersion;
  final Value<int?> refreshIntervalDays;
  final Value<bool> isRequired;
  final Value<int> displayOrder;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  const PartnerConsentConfigsCompanion({
    this.configId = const Value.absent(),
    this.userId = const Value.absent(),
    this.partnerId = const Value.absent(),
    this.topicId = const Value.absent(),
    this.configData = const Value.absent(),
    this.configSummary = const Value.absent(),
    this.completedAt = const Value.absent(),
    this.scoreContribution = const Value.absent(),
    this.version = const Value.absent(),
    this.topicVersion = const Value.absent(),
    this.refreshIntervalDays = const Value.absent(),
    this.isRequired = const Value.absent(),
    this.displayOrder = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  PartnerConsentConfigsCompanion.insert({
    this.configId = const Value.absent(),
    required String userId,
    required int partnerId,
    required String topicId,
    required String configData,
    this.configSummary = const Value.absent(),
    this.completedAt = const Value.absent(),
    this.scoreContribution = const Value.absent(),
    this.version = const Value.absent(),
    this.topicVersion = const Value.absent(),
    this.refreshIntervalDays = const Value.absent(),
    this.isRequired = const Value.absent(),
    this.displayOrder = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  }) : userId = Value(userId),
       partnerId = Value(partnerId),
       topicId = Value(topicId),
       configData = Value(configData);
  static Insertable<PartnerConsentConfig> custom({
    Expression<int>? configId,
    Expression<String>? userId,
    Expression<int>? partnerId,
    Expression<String>? topicId,
    Expression<String>? configData,
    Expression<String>? configSummary,
    Expression<DateTime>? completedAt,
    Expression<int>? scoreContribution,
    Expression<int>? version,
    Expression<String>? topicVersion,
    Expression<int>? refreshIntervalDays,
    Expression<bool>? isRequired,
    Expression<int>? displayOrder,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (configId != null) 'config_id': configId,
      if (userId != null) 'user_id': userId,
      if (partnerId != null) 'partner_id': partnerId,
      if (topicId != null) 'topic_id': topicId,
      if (configData != null) 'config_data': configData,
      if (configSummary != null) 'config_summary': configSummary,
      if (completedAt != null) 'completed_at': completedAt,
      if (scoreContribution != null) 'score_contribution': scoreContribution,
      if (version != null) 'version': version,
      if (topicVersion != null) 'topic_version': topicVersion,
      if (refreshIntervalDays != null)
        'refresh_interval_days': refreshIntervalDays,
      if (isRequired != null) 'is_required': isRequired,
      if (displayOrder != null) 'display_order': displayOrder,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  PartnerConsentConfigsCompanion copyWith({
    Value<int>? configId,
    Value<String>? userId,
    Value<int>? partnerId,
    Value<String>? topicId,
    Value<String>? configData,
    Value<String?>? configSummary,
    Value<DateTime?>? completedAt,
    Value<int>? scoreContribution,
    Value<int>? version,
    Value<String>? topicVersion,
    Value<int?>? refreshIntervalDays,
    Value<bool>? isRequired,
    Value<int>? displayOrder,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
  }) {
    return PartnerConsentConfigsCompanion(
      configId: configId ?? this.configId,
      userId: userId ?? this.userId,
      partnerId: partnerId ?? this.partnerId,
      topicId: topicId ?? this.topicId,
      configData: configData ?? this.configData,
      configSummary: configSummary ?? this.configSummary,
      completedAt: completedAt ?? this.completedAt,
      scoreContribution: scoreContribution ?? this.scoreContribution,
      version: version ?? this.version,
      topicVersion: topicVersion ?? this.topicVersion,
      refreshIntervalDays: refreshIntervalDays ?? this.refreshIntervalDays,
      isRequired: isRequired ?? this.isRequired,
      displayOrder: displayOrder ?? this.displayOrder,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (configId.present) {
      map['config_id'] = Variable<int>(configId.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (partnerId.present) {
      map['partner_id'] = Variable<int>(partnerId.value);
    }
    if (topicId.present) {
      map['topic_id'] = Variable<String>(topicId.value);
    }
    if (configData.present) {
      map['config_data'] = Variable<String>(configData.value);
    }
    if (configSummary.present) {
      map['config_summary'] = Variable<String>(configSummary.value);
    }
    if (completedAt.present) {
      map['completed_at'] = Variable<DateTime>(completedAt.value);
    }
    if (scoreContribution.present) {
      map['score_contribution'] = Variable<int>(scoreContribution.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (topicVersion.present) {
      map['topic_version'] = Variable<String>(topicVersion.value);
    }
    if (refreshIntervalDays.present) {
      map['refresh_interval_days'] = Variable<int>(refreshIntervalDays.value);
    }
    if (isRequired.present) {
      map['is_required'] = Variable<bool>(isRequired.value);
    }
    if (displayOrder.present) {
      map['display_order'] = Variable<int>(displayOrder.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PartnerConsentConfigsCompanion(')
          ..write('configId: $configId, ')
          ..write('userId: $userId, ')
          ..write('partnerId: $partnerId, ')
          ..write('topicId: $topicId, ')
          ..write('configData: $configData, ')
          ..write('configSummary: $configSummary, ')
          ..write('completedAt: $completedAt, ')
          ..write('scoreContribution: $scoreContribution, ')
          ..write('version: $version, ')
          ..write('topicVersion: $topicVersion, ')
          ..write('refreshIntervalDays: $refreshIntervalDays, ')
          ..write('isRequired: $isRequired, ')
          ..write('displayOrder: $displayOrder, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $ConsentTopicRegistriesTable extends ConsentTopicRegistries
    with TableInfo<$ConsentTopicRegistriesTable, ConsentTopicRegistry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ConsentTopicRegistriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _topicIdMeta = const VerificationMeta(
    'topicId',
  );
  @override
  late final GeneratedColumn<String> topicId = GeneratedColumn<String>(
    'topic_id',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 100,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _displayNameMeta = const VerificationMeta(
    'displayName',
  );
  @override
  late final GeneratedColumn<String> displayName = GeneratedColumn<String>(
    'display_name',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 200,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _iconNameMeta = const VerificationMeta(
    'iconName',
  );
  @override
  late final GeneratedColumn<String> iconName = GeneratedColumn<String>(
    'icon_name',
    aliasedName,
    true,
    additionalChecks: GeneratedColumn.checkTextLength(maxTextLength: 100),
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _topicTypeMeta = const VerificationMeta(
    'topicType',
  );
  @override
  late final GeneratedColumn<String> topicType = GeneratedColumn<String>(
    'topic_type',
    aliasedName,
    false,
    check: () => const CustomExpression(
      "topic_type IN ('configuration', 'discussion', 'practice', 'toggle', 'custom')",
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _defaultDisplayOrderMeta =
      const VerificationMeta('defaultDisplayOrder');
  @override
  late final GeneratedColumn<int> defaultDisplayOrder = GeneratedColumn<int>(
    'default_display_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _schemaVersionMeta = const VerificationMeta(
    'schemaVersion',
  );
  @override
  late final GeneratedColumn<String> schemaVersion = GeneratedColumn<String>(
    'schema_version',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(maxTextLength: 20),
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('1.0'),
  );
  static const VerificationMeta _minAppVersionMeta = const VerificationMeta(
    'minAppVersion',
  );
  @override
  late final GeneratedColumn<String> minAppVersion = GeneratedColumn<String>(
    'min_app_version',
    aliasedName,
    true,
    additionalChecks: GeneratedColumn.checkTextLength(maxTextLength: 20),
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _maxScoreContributionMeta =
      const VerificationMeta('maxScoreContribution');
  @override
  late final GeneratedColumn<int> maxScoreContribution = GeneratedColumn<int>(
    'max_score_contribution',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _refreshIntervalDaysMeta =
      const VerificationMeta('refreshIntervalDays');
  @override
  late final GeneratedColumn<int> refreshIntervalDays = GeneratedColumn<int>(
    'refresh_interval_days',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isEnabledMeta = const VerificationMeta(
    'isEnabled',
  );
  @override
  late final GeneratedColumn<bool> isEnabled = GeneratedColumn<bool>(
    'is_enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_enabled" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    topicId,
    displayName,
    description,
    iconName,
    topicType,
    defaultDisplayOrder,
    schemaVersion,
    minAppVersion,
    maxScoreContribution,
    refreshIntervalDays,
    isEnabled,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'consent_topic_registries';
  @override
  VerificationContext validateIntegrity(
    Insertable<ConsentTopicRegistry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('topic_id')) {
      context.handle(
        _topicIdMeta,
        topicId.isAcceptableOrUnknown(data['topic_id']!, _topicIdMeta),
      );
    } else if (isInserting) {
      context.missing(_topicIdMeta);
    }
    if (data.containsKey('display_name')) {
      context.handle(
        _displayNameMeta,
        displayName.isAcceptableOrUnknown(
          data['display_name']!,
          _displayNameMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_displayNameMeta);
    }
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
      );
    }
    if (data.containsKey('icon_name')) {
      context.handle(
        _iconNameMeta,
        iconName.isAcceptableOrUnknown(data['icon_name']!, _iconNameMeta),
      );
    }
    if (data.containsKey('topic_type')) {
      context.handle(
        _topicTypeMeta,
        topicType.isAcceptableOrUnknown(data['topic_type']!, _topicTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_topicTypeMeta);
    }
    if (data.containsKey('default_display_order')) {
      context.handle(
        _defaultDisplayOrderMeta,
        defaultDisplayOrder.isAcceptableOrUnknown(
          data['default_display_order']!,
          _defaultDisplayOrderMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_defaultDisplayOrderMeta);
    }
    if (data.containsKey('schema_version')) {
      context.handle(
        _schemaVersionMeta,
        schemaVersion.isAcceptableOrUnknown(
          data['schema_version']!,
          _schemaVersionMeta,
        ),
      );
    }
    if (data.containsKey('min_app_version')) {
      context.handle(
        _minAppVersionMeta,
        minAppVersion.isAcceptableOrUnknown(
          data['min_app_version']!,
          _minAppVersionMeta,
        ),
      );
    }
    if (data.containsKey('max_score_contribution')) {
      context.handle(
        _maxScoreContributionMeta,
        maxScoreContribution.isAcceptableOrUnknown(
          data['max_score_contribution']!,
          _maxScoreContributionMeta,
        ),
      );
    }
    if (data.containsKey('refresh_interval_days')) {
      context.handle(
        _refreshIntervalDaysMeta,
        refreshIntervalDays.isAcceptableOrUnknown(
          data['refresh_interval_days']!,
          _refreshIntervalDaysMeta,
        ),
      );
    }
    if (data.containsKey('is_enabled')) {
      context.handle(
        _isEnabledMeta,
        isEnabled.isAcceptableOrUnknown(data['is_enabled']!, _isEnabledMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {topicId};
  @override
  ConsentTopicRegistry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ConsentTopicRegistry(
      topicId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}topic_id'],
      )!,
      displayName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}display_name'],
      )!,
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      ),
      iconName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}icon_name'],
      ),
      topicType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}topic_type'],
      )!,
      defaultDisplayOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}default_display_order'],
      )!,
      schemaVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}schema_version'],
      )!,
      minAppVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}min_app_version'],
      ),
      maxScoreContribution: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}max_score_contribution'],
      )!,
      refreshIntervalDays: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}refresh_interval_days'],
      ),
      isEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_enabled'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $ConsentTopicRegistriesTable createAlias(String alias) {
    return $ConsentTopicRegistriesTable(attachedDatabase, alias);
  }
}

class ConsentTopicRegistry extends DataClass
    implements Insertable<ConsentTopicRegistry> {
  final String topicId;
  final String displayName;
  final String? description;
  final String? iconName;
  final String topicType;
  final int defaultDisplayOrder;
  final String schemaVersion;
  final String? minAppVersion;
  final int maxScoreContribution;
  final int? refreshIntervalDays;
  final bool isEnabled;
  final DateTime createdAt;
  final DateTime updatedAt;
  const ConsentTopicRegistry({
    required this.topicId,
    required this.displayName,
    this.description,
    this.iconName,
    required this.topicType,
    required this.defaultDisplayOrder,
    required this.schemaVersion,
    this.minAppVersion,
    required this.maxScoreContribution,
    this.refreshIntervalDays,
    required this.isEnabled,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['topic_id'] = Variable<String>(topicId);
    map['display_name'] = Variable<String>(displayName);
    if (!nullToAbsent || description != null) {
      map['description'] = Variable<String>(description);
    }
    if (!nullToAbsent || iconName != null) {
      map['icon_name'] = Variable<String>(iconName);
    }
    map['topic_type'] = Variable<String>(topicType);
    map['default_display_order'] = Variable<int>(defaultDisplayOrder);
    map['schema_version'] = Variable<String>(schemaVersion);
    if (!nullToAbsent || minAppVersion != null) {
      map['min_app_version'] = Variable<String>(minAppVersion);
    }
    map['max_score_contribution'] = Variable<int>(maxScoreContribution);
    if (!nullToAbsent || refreshIntervalDays != null) {
      map['refresh_interval_days'] = Variable<int>(refreshIntervalDays);
    }
    map['is_enabled'] = Variable<bool>(isEnabled);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  ConsentTopicRegistriesCompanion toCompanion(bool nullToAbsent) {
    return ConsentTopicRegistriesCompanion(
      topicId: Value(topicId),
      displayName: Value(displayName),
      description: description == null && nullToAbsent
          ? const Value.absent()
          : Value(description),
      iconName: iconName == null && nullToAbsent
          ? const Value.absent()
          : Value(iconName),
      topicType: Value(topicType),
      defaultDisplayOrder: Value(defaultDisplayOrder),
      schemaVersion: Value(schemaVersion),
      minAppVersion: minAppVersion == null && nullToAbsent
          ? const Value.absent()
          : Value(minAppVersion),
      maxScoreContribution: Value(maxScoreContribution),
      refreshIntervalDays: refreshIntervalDays == null && nullToAbsent
          ? const Value.absent()
          : Value(refreshIntervalDays),
      isEnabled: Value(isEnabled),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory ConsentTopicRegistry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ConsentTopicRegistry(
      topicId: serializer.fromJson<String>(json['topicId']),
      displayName: serializer.fromJson<String>(json['displayName']),
      description: serializer.fromJson<String?>(json['description']),
      iconName: serializer.fromJson<String?>(json['iconName']),
      topicType: serializer.fromJson<String>(json['topicType']),
      defaultDisplayOrder: serializer.fromJson<int>(
        json['defaultDisplayOrder'],
      ),
      schemaVersion: serializer.fromJson<String>(json['schemaVersion']),
      minAppVersion: serializer.fromJson<String?>(json['minAppVersion']),
      maxScoreContribution: serializer.fromJson<int>(
        json['maxScoreContribution'],
      ),
      refreshIntervalDays: serializer.fromJson<int?>(
        json['refreshIntervalDays'],
      ),
      isEnabled: serializer.fromJson<bool>(json['isEnabled']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'topicId': serializer.toJson<String>(topicId),
      'displayName': serializer.toJson<String>(displayName),
      'description': serializer.toJson<String?>(description),
      'iconName': serializer.toJson<String?>(iconName),
      'topicType': serializer.toJson<String>(topicType),
      'defaultDisplayOrder': serializer.toJson<int>(defaultDisplayOrder),
      'schemaVersion': serializer.toJson<String>(schemaVersion),
      'minAppVersion': serializer.toJson<String?>(minAppVersion),
      'maxScoreContribution': serializer.toJson<int>(maxScoreContribution),
      'refreshIntervalDays': serializer.toJson<int?>(refreshIntervalDays),
      'isEnabled': serializer.toJson<bool>(isEnabled),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  ConsentTopicRegistry copyWith({
    String? topicId,
    String? displayName,
    Value<String?> description = const Value.absent(),
    Value<String?> iconName = const Value.absent(),
    String? topicType,
    int? defaultDisplayOrder,
    String? schemaVersion,
    Value<String?> minAppVersion = const Value.absent(),
    int? maxScoreContribution,
    Value<int?> refreshIntervalDays = const Value.absent(),
    bool? isEnabled,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => ConsentTopicRegistry(
    topicId: topicId ?? this.topicId,
    displayName: displayName ?? this.displayName,
    description: description.present ? description.value : this.description,
    iconName: iconName.present ? iconName.value : this.iconName,
    topicType: topicType ?? this.topicType,
    defaultDisplayOrder: defaultDisplayOrder ?? this.defaultDisplayOrder,
    schemaVersion: schemaVersion ?? this.schemaVersion,
    minAppVersion: minAppVersion.present
        ? minAppVersion.value
        : this.minAppVersion,
    maxScoreContribution: maxScoreContribution ?? this.maxScoreContribution,
    refreshIntervalDays: refreshIntervalDays.present
        ? refreshIntervalDays.value
        : this.refreshIntervalDays,
    isEnabled: isEnabled ?? this.isEnabled,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  ConsentTopicRegistry copyWithCompanion(ConsentTopicRegistriesCompanion data) {
    return ConsentTopicRegistry(
      topicId: data.topicId.present ? data.topicId.value : this.topicId,
      displayName: data.displayName.present
          ? data.displayName.value
          : this.displayName,
      description: data.description.present
          ? data.description.value
          : this.description,
      iconName: data.iconName.present ? data.iconName.value : this.iconName,
      topicType: data.topicType.present ? data.topicType.value : this.topicType,
      defaultDisplayOrder: data.defaultDisplayOrder.present
          ? data.defaultDisplayOrder.value
          : this.defaultDisplayOrder,
      schemaVersion: data.schemaVersion.present
          ? data.schemaVersion.value
          : this.schemaVersion,
      minAppVersion: data.minAppVersion.present
          ? data.minAppVersion.value
          : this.minAppVersion,
      maxScoreContribution: data.maxScoreContribution.present
          ? data.maxScoreContribution.value
          : this.maxScoreContribution,
      refreshIntervalDays: data.refreshIntervalDays.present
          ? data.refreshIntervalDays.value
          : this.refreshIntervalDays,
      isEnabled: data.isEnabled.present ? data.isEnabled.value : this.isEnabled,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ConsentTopicRegistry(')
          ..write('topicId: $topicId, ')
          ..write('displayName: $displayName, ')
          ..write('description: $description, ')
          ..write('iconName: $iconName, ')
          ..write('topicType: $topicType, ')
          ..write('defaultDisplayOrder: $defaultDisplayOrder, ')
          ..write('schemaVersion: $schemaVersion, ')
          ..write('minAppVersion: $minAppVersion, ')
          ..write('maxScoreContribution: $maxScoreContribution, ')
          ..write('refreshIntervalDays: $refreshIntervalDays, ')
          ..write('isEnabled: $isEnabled, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    topicId,
    displayName,
    description,
    iconName,
    topicType,
    defaultDisplayOrder,
    schemaVersion,
    minAppVersion,
    maxScoreContribution,
    refreshIntervalDays,
    isEnabled,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ConsentTopicRegistry &&
          other.topicId == this.topicId &&
          other.displayName == this.displayName &&
          other.description == this.description &&
          other.iconName == this.iconName &&
          other.topicType == this.topicType &&
          other.defaultDisplayOrder == this.defaultDisplayOrder &&
          other.schemaVersion == this.schemaVersion &&
          other.minAppVersion == this.minAppVersion &&
          other.maxScoreContribution == this.maxScoreContribution &&
          other.refreshIntervalDays == this.refreshIntervalDays &&
          other.isEnabled == this.isEnabled &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class ConsentTopicRegistriesCompanion
    extends UpdateCompanion<ConsentTopicRegistry> {
  final Value<String> topicId;
  final Value<String> displayName;
  final Value<String?> description;
  final Value<String?> iconName;
  final Value<String> topicType;
  final Value<int> defaultDisplayOrder;
  final Value<String> schemaVersion;
  final Value<String?> minAppVersion;
  final Value<int> maxScoreContribution;
  final Value<int?> refreshIntervalDays;
  final Value<bool> isEnabled;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const ConsentTopicRegistriesCompanion({
    this.topicId = const Value.absent(),
    this.displayName = const Value.absent(),
    this.description = const Value.absent(),
    this.iconName = const Value.absent(),
    this.topicType = const Value.absent(),
    this.defaultDisplayOrder = const Value.absent(),
    this.schemaVersion = const Value.absent(),
    this.minAppVersion = const Value.absent(),
    this.maxScoreContribution = const Value.absent(),
    this.refreshIntervalDays = const Value.absent(),
    this.isEnabled = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ConsentTopicRegistriesCompanion.insert({
    required String topicId,
    required String displayName,
    this.description = const Value.absent(),
    this.iconName = const Value.absent(),
    required String topicType,
    required int defaultDisplayOrder,
    this.schemaVersion = const Value.absent(),
    this.minAppVersion = const Value.absent(),
    this.maxScoreContribution = const Value.absent(),
    this.refreshIntervalDays = const Value.absent(),
    this.isEnabled = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : topicId = Value(topicId),
       displayName = Value(displayName),
       topicType = Value(topicType),
       defaultDisplayOrder = Value(defaultDisplayOrder);
  static Insertable<ConsentTopicRegistry> custom({
    Expression<String>? topicId,
    Expression<String>? displayName,
    Expression<String>? description,
    Expression<String>? iconName,
    Expression<String>? topicType,
    Expression<int>? defaultDisplayOrder,
    Expression<String>? schemaVersion,
    Expression<String>? minAppVersion,
    Expression<int>? maxScoreContribution,
    Expression<int>? refreshIntervalDays,
    Expression<bool>? isEnabled,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (topicId != null) 'topic_id': topicId,
      if (displayName != null) 'display_name': displayName,
      if (description != null) 'description': description,
      if (iconName != null) 'icon_name': iconName,
      if (topicType != null) 'topic_type': topicType,
      if (defaultDisplayOrder != null)
        'default_display_order': defaultDisplayOrder,
      if (schemaVersion != null) 'schema_version': schemaVersion,
      if (minAppVersion != null) 'min_app_version': minAppVersion,
      if (maxScoreContribution != null)
        'max_score_contribution': maxScoreContribution,
      if (refreshIntervalDays != null)
        'refresh_interval_days': refreshIntervalDays,
      if (isEnabled != null) 'is_enabled': isEnabled,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ConsentTopicRegistriesCompanion copyWith({
    Value<String>? topicId,
    Value<String>? displayName,
    Value<String?>? description,
    Value<String?>? iconName,
    Value<String>? topicType,
    Value<int>? defaultDisplayOrder,
    Value<String>? schemaVersion,
    Value<String?>? minAppVersion,
    Value<int>? maxScoreContribution,
    Value<int?>? refreshIntervalDays,
    Value<bool>? isEnabled,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return ConsentTopicRegistriesCompanion(
      topicId: topicId ?? this.topicId,
      displayName: displayName ?? this.displayName,
      description: description ?? this.description,
      iconName: iconName ?? this.iconName,
      topicType: topicType ?? this.topicType,
      defaultDisplayOrder: defaultDisplayOrder ?? this.defaultDisplayOrder,
      schemaVersion: schemaVersion ?? this.schemaVersion,
      minAppVersion: minAppVersion ?? this.minAppVersion,
      maxScoreContribution: maxScoreContribution ?? this.maxScoreContribution,
      refreshIntervalDays: refreshIntervalDays ?? this.refreshIntervalDays,
      isEnabled: isEnabled ?? this.isEnabled,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (topicId.present) {
      map['topic_id'] = Variable<String>(topicId.value);
    }
    if (displayName.present) {
      map['display_name'] = Variable<String>(displayName.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (iconName.present) {
      map['icon_name'] = Variable<String>(iconName.value);
    }
    if (topicType.present) {
      map['topic_type'] = Variable<String>(topicType.value);
    }
    if (defaultDisplayOrder.present) {
      map['default_display_order'] = Variable<int>(defaultDisplayOrder.value);
    }
    if (schemaVersion.present) {
      map['schema_version'] = Variable<String>(schemaVersion.value);
    }
    if (minAppVersion.present) {
      map['min_app_version'] = Variable<String>(minAppVersion.value);
    }
    if (maxScoreContribution.present) {
      map['max_score_contribution'] = Variable<int>(maxScoreContribution.value);
    }
    if (refreshIntervalDays.present) {
      map['refresh_interval_days'] = Variable<int>(refreshIntervalDays.value);
    }
    if (isEnabled.present) {
      map['is_enabled'] = Variable<bool>(isEnabled.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ConsentTopicRegistriesCompanion(')
          ..write('topicId: $topicId, ')
          ..write('displayName: $displayName, ')
          ..write('description: $description, ')
          ..write('iconName: $iconName, ')
          ..write('topicType: $topicType, ')
          ..write('defaultDisplayOrder: $defaultDisplayOrder, ')
          ..write('schemaVersion: $schemaVersion, ')
          ..write('minAppVersion: $minAppVersion, ')
          ..write('maxScoreContribution: $maxScoreContribution, ')
          ..write('refreshIntervalDays: $refreshIntervalDays, ')
          ..write('isEnabled: $isEnabled, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $RelationshipMilestonesTable extends RelationshipMilestones
    with TableInfo<$RelationshipMilestonesTable, RelationshipMilestone> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RelationshipMilestonesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _milestoneIdMeta = const VerificationMeta(
    'milestoneId',
  );
  @override
  late final GeneratedColumn<int> milestoneId = GeneratedColumn<int>(
    'milestone_id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
    'user_id',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 8,
      maxTextLength: 64,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _partnerIdMeta = const VerificationMeta(
    'partnerId',
  );
  @override
  late final GeneratedColumn<int> partnerId = GeneratedColumn<int>(
    'partner_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _milestoneTypeMeta = const VerificationMeta(
    'milestoneType',
  );
  @override
  late final GeneratedColumn<String> milestoneType = GeneratedColumn<String>(
    'milestone_type',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 100,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _milestoneDateMeta = const VerificationMeta(
    'milestoneDate',
  );
  @override
  late final GeneratedColumn<DateTime> milestoneDate =
      GeneratedColumn<DateTime>(
        'milestone_date',
        aliasedName,
        false,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isCelebratedMeta = const VerificationMeta(
    'isCelebrated',
  );
  @override
  late final GeneratedColumn<bool> isCelebrated = GeneratedColumn<bool>(
    'is_celebrated',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_celebrated" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _celebrationDataMeta = const VerificationMeta(
    'celebrationData',
  );
  @override
  late final GeneratedColumn<String> celebrationData = GeneratedColumn<String>(
    'celebration_data',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    milestoneId,
    userId,
    partnerId,
    milestoneType,
    milestoneDate,
    description,
    isCelebrated,
    celebrationData,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'relationship_milestones';
  @override
  VerificationContext validateIntegrity(
    Insertable<RelationshipMilestone> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('milestone_id')) {
      context.handle(
        _milestoneIdMeta,
        milestoneId.isAcceptableOrUnknown(
          data['milestone_id']!,
          _milestoneIdMeta,
        ),
      );
    }
    if (data.containsKey('user_id')) {
      context.handle(
        _userIdMeta,
        userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta),
      );
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('partner_id')) {
      context.handle(
        _partnerIdMeta,
        partnerId.isAcceptableOrUnknown(data['partner_id']!, _partnerIdMeta),
      );
    } else if (isInserting) {
      context.missing(_partnerIdMeta);
    }
    if (data.containsKey('milestone_type')) {
      context.handle(
        _milestoneTypeMeta,
        milestoneType.isAcceptableOrUnknown(
          data['milestone_type']!,
          _milestoneTypeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_milestoneTypeMeta);
    }
    if (data.containsKey('milestone_date')) {
      context.handle(
        _milestoneDateMeta,
        milestoneDate.isAcceptableOrUnknown(
          data['milestone_date']!,
          _milestoneDateMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_milestoneDateMeta);
    }
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
      );
    }
    if (data.containsKey('is_celebrated')) {
      context.handle(
        _isCelebratedMeta,
        isCelebrated.isAcceptableOrUnknown(
          data['is_celebrated']!,
          _isCelebratedMeta,
        ),
      );
    }
    if (data.containsKey('celebration_data')) {
      context.handle(
        _celebrationDataMeta,
        celebrationData.isAcceptableOrUnknown(
          data['celebration_data']!,
          _celebrationDataMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {milestoneId};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {userId, partnerId, milestoneType, milestoneDate},
  ];
  @override
  RelationshipMilestone map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RelationshipMilestone(
      milestoneId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}milestone_id'],
      )!,
      userId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_id'],
      )!,
      partnerId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}partner_id'],
      )!,
      milestoneType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}milestone_type'],
      )!,
      milestoneDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}milestone_date'],
      )!,
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      ),
      isCelebrated: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_celebrated'],
      )!,
      celebrationData: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}celebration_data'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $RelationshipMilestonesTable createAlias(String alias) {
    return $RelationshipMilestonesTable(attachedDatabase, alias);
  }
}

class RelationshipMilestone extends DataClass
    implements Insertable<RelationshipMilestone> {
  final int milestoneId;
  final String userId;
  final int partnerId;
  final String milestoneType;
  final DateTime milestoneDate;
  final String? description;
  final bool isCelebrated;
  final String? celebrationData;
  final DateTime createdAt;
  final DateTime updatedAt;
  const RelationshipMilestone({
    required this.milestoneId,
    required this.userId,
    required this.partnerId,
    required this.milestoneType,
    required this.milestoneDate,
    this.description,
    required this.isCelebrated,
    this.celebrationData,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['milestone_id'] = Variable<int>(milestoneId);
    map['user_id'] = Variable<String>(userId);
    map['partner_id'] = Variable<int>(partnerId);
    map['milestone_type'] = Variable<String>(milestoneType);
    map['milestone_date'] = Variable<DateTime>(milestoneDate);
    if (!nullToAbsent || description != null) {
      map['description'] = Variable<String>(description);
    }
    map['is_celebrated'] = Variable<bool>(isCelebrated);
    if (!nullToAbsent || celebrationData != null) {
      map['celebration_data'] = Variable<String>(celebrationData);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  RelationshipMilestonesCompanion toCompanion(bool nullToAbsent) {
    return RelationshipMilestonesCompanion(
      milestoneId: Value(milestoneId),
      userId: Value(userId),
      partnerId: Value(partnerId),
      milestoneType: Value(milestoneType),
      milestoneDate: Value(milestoneDate),
      description: description == null && nullToAbsent
          ? const Value.absent()
          : Value(description),
      isCelebrated: Value(isCelebrated),
      celebrationData: celebrationData == null && nullToAbsent
          ? const Value.absent()
          : Value(celebrationData),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory RelationshipMilestone.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RelationshipMilestone(
      milestoneId: serializer.fromJson<int>(json['milestoneId']),
      userId: serializer.fromJson<String>(json['userId']),
      partnerId: serializer.fromJson<int>(json['partnerId']),
      milestoneType: serializer.fromJson<String>(json['milestoneType']),
      milestoneDate: serializer.fromJson<DateTime>(json['milestoneDate']),
      description: serializer.fromJson<String?>(json['description']),
      isCelebrated: serializer.fromJson<bool>(json['isCelebrated']),
      celebrationData: serializer.fromJson<String?>(json['celebrationData']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'milestoneId': serializer.toJson<int>(milestoneId),
      'userId': serializer.toJson<String>(userId),
      'partnerId': serializer.toJson<int>(partnerId),
      'milestoneType': serializer.toJson<String>(milestoneType),
      'milestoneDate': serializer.toJson<DateTime>(milestoneDate),
      'description': serializer.toJson<String?>(description),
      'isCelebrated': serializer.toJson<bool>(isCelebrated),
      'celebrationData': serializer.toJson<String?>(celebrationData),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  RelationshipMilestone copyWith({
    int? milestoneId,
    String? userId,
    int? partnerId,
    String? milestoneType,
    DateTime? milestoneDate,
    Value<String?> description = const Value.absent(),
    bool? isCelebrated,
    Value<String?> celebrationData = const Value.absent(),
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => RelationshipMilestone(
    milestoneId: milestoneId ?? this.milestoneId,
    userId: userId ?? this.userId,
    partnerId: partnerId ?? this.partnerId,
    milestoneType: milestoneType ?? this.milestoneType,
    milestoneDate: milestoneDate ?? this.milestoneDate,
    description: description.present ? description.value : this.description,
    isCelebrated: isCelebrated ?? this.isCelebrated,
    celebrationData: celebrationData.present
        ? celebrationData.value
        : this.celebrationData,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  RelationshipMilestone copyWithCompanion(
    RelationshipMilestonesCompanion data,
  ) {
    return RelationshipMilestone(
      milestoneId: data.milestoneId.present
          ? data.milestoneId.value
          : this.milestoneId,
      userId: data.userId.present ? data.userId.value : this.userId,
      partnerId: data.partnerId.present ? data.partnerId.value : this.partnerId,
      milestoneType: data.milestoneType.present
          ? data.milestoneType.value
          : this.milestoneType,
      milestoneDate: data.milestoneDate.present
          ? data.milestoneDate.value
          : this.milestoneDate,
      description: data.description.present
          ? data.description.value
          : this.description,
      isCelebrated: data.isCelebrated.present
          ? data.isCelebrated.value
          : this.isCelebrated,
      celebrationData: data.celebrationData.present
          ? data.celebrationData.value
          : this.celebrationData,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RelationshipMilestone(')
          ..write('milestoneId: $milestoneId, ')
          ..write('userId: $userId, ')
          ..write('partnerId: $partnerId, ')
          ..write('milestoneType: $milestoneType, ')
          ..write('milestoneDate: $milestoneDate, ')
          ..write('description: $description, ')
          ..write('isCelebrated: $isCelebrated, ')
          ..write('celebrationData: $celebrationData, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    milestoneId,
    userId,
    partnerId,
    milestoneType,
    milestoneDate,
    description,
    isCelebrated,
    celebrationData,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RelationshipMilestone &&
          other.milestoneId == this.milestoneId &&
          other.userId == this.userId &&
          other.partnerId == this.partnerId &&
          other.milestoneType == this.milestoneType &&
          other.milestoneDate == this.milestoneDate &&
          other.description == this.description &&
          other.isCelebrated == this.isCelebrated &&
          other.celebrationData == this.celebrationData &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class RelationshipMilestonesCompanion
    extends UpdateCompanion<RelationshipMilestone> {
  final Value<int> milestoneId;
  final Value<String> userId;
  final Value<int> partnerId;
  final Value<String> milestoneType;
  final Value<DateTime> milestoneDate;
  final Value<String?> description;
  final Value<bool> isCelebrated;
  final Value<String?> celebrationData;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  const RelationshipMilestonesCompanion({
    this.milestoneId = const Value.absent(),
    this.userId = const Value.absent(),
    this.partnerId = const Value.absent(),
    this.milestoneType = const Value.absent(),
    this.milestoneDate = const Value.absent(),
    this.description = const Value.absent(),
    this.isCelebrated = const Value.absent(),
    this.celebrationData = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  RelationshipMilestonesCompanion.insert({
    this.milestoneId = const Value.absent(),
    required String userId,
    required int partnerId,
    required String milestoneType,
    required DateTime milestoneDate,
    this.description = const Value.absent(),
    this.isCelebrated = const Value.absent(),
    this.celebrationData = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  }) : userId = Value(userId),
       partnerId = Value(partnerId),
       milestoneType = Value(milestoneType),
       milestoneDate = Value(milestoneDate);
  static Insertable<RelationshipMilestone> custom({
    Expression<int>? milestoneId,
    Expression<String>? userId,
    Expression<int>? partnerId,
    Expression<String>? milestoneType,
    Expression<DateTime>? milestoneDate,
    Expression<String>? description,
    Expression<bool>? isCelebrated,
    Expression<String>? celebrationData,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (milestoneId != null) 'milestone_id': milestoneId,
      if (userId != null) 'user_id': userId,
      if (partnerId != null) 'partner_id': partnerId,
      if (milestoneType != null) 'milestone_type': milestoneType,
      if (milestoneDate != null) 'milestone_date': milestoneDate,
      if (description != null) 'description': description,
      if (isCelebrated != null) 'is_celebrated': isCelebrated,
      if (celebrationData != null) 'celebration_data': celebrationData,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  RelationshipMilestonesCompanion copyWith({
    Value<int>? milestoneId,
    Value<String>? userId,
    Value<int>? partnerId,
    Value<String>? milestoneType,
    Value<DateTime>? milestoneDate,
    Value<String?>? description,
    Value<bool>? isCelebrated,
    Value<String?>? celebrationData,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
  }) {
    return RelationshipMilestonesCompanion(
      milestoneId: milestoneId ?? this.milestoneId,
      userId: userId ?? this.userId,
      partnerId: partnerId ?? this.partnerId,
      milestoneType: milestoneType ?? this.milestoneType,
      milestoneDate: milestoneDate ?? this.milestoneDate,
      description: description ?? this.description,
      isCelebrated: isCelebrated ?? this.isCelebrated,
      celebrationData: celebrationData ?? this.celebrationData,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (milestoneId.present) {
      map['milestone_id'] = Variable<int>(milestoneId.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (partnerId.present) {
      map['partner_id'] = Variable<int>(partnerId.value);
    }
    if (milestoneType.present) {
      map['milestone_type'] = Variable<String>(milestoneType.value);
    }
    if (milestoneDate.present) {
      map['milestone_date'] = Variable<DateTime>(milestoneDate.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (isCelebrated.present) {
      map['is_celebrated'] = Variable<bool>(isCelebrated.value);
    }
    if (celebrationData.present) {
      map['celebration_data'] = Variable<String>(celebrationData.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RelationshipMilestonesCompanion(')
          ..write('milestoneId: $milestoneId, ')
          ..write('userId: $userId, ')
          ..write('partnerId: $partnerId, ')
          ..write('milestoneType: $milestoneType, ')
          ..write('milestoneDate: $milestoneDate, ')
          ..write('description: $description, ')
          ..write('isCelebrated: $isCelebrated, ')
          ..write('celebrationData: $celebrationData, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $StdTestDocumentsTable extends StdTestDocuments
    with TableInfo<$StdTestDocumentsTable, StdTestDocument> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $StdTestDocumentsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _documentIdMeta = const VerificationMeta(
    'documentId',
  );
  @override
  late final GeneratedColumn<int> documentId = GeneratedColumn<int>(
    'document_id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
    'user_id',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 8,
      maxTextLength: 64,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fileNameMeta = const VerificationMeta(
    'fileName',
  );
  @override
  late final GeneratedColumn<String> fileName = GeneratedColumn<String>(
    'file_name',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 255,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _filePathMeta = const VerificationMeta(
    'filePath',
  );
  @override
  late final GeneratedColumn<String> filePath = GeneratedColumn<String>(
    'file_path',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fileSizeBytesMeta = const VerificationMeta(
    'fileSizeBytes',
  );
  @override
  late final GeneratedColumn<int> fileSizeBytes = GeneratedColumn<int>(
    'file_size_bytes',
    aliasedName,
    false,
    check: () => const CustomExpression('file_size_bytes >= 0'),
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _testDateMeta = const VerificationMeta(
    'testDate',
  );
  @override
  late final GeneratedColumn<DateTime> testDate = GeneratedColumn<DateTime>(
    'test_date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _healthcareVisitDateMeta =
      const VerificationMeta('healthcareVisitDate');
  @override
  late final GeneratedColumn<DateTime> healthcareVisitDate =
      GeneratedColumn<DateTime>(
        'healthcare_visit_date',
        aliasedName,
        false,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _testResultsJsonMeta = const VerificationMeta(
    'testResultsJson',
  );
  @override
  late final GeneratedColumn<String> testResultsJson = GeneratedColumn<String>(
    'test_results_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _attestationSawHealthcareWorkerMeta =
      const VerificationMeta('attestationSawHealthcareWorker');
  @override
  late final GeneratedColumn<bool> attestationSawHealthcareWorker =
      GeneratedColumn<bool>(
        'attestation_saw_healthcare_worker',
        aliasedName,
        false,
        type: DriftSqlType.bool,
        requiredDuringInsert: false,
        defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("attestation_saw_healthcare_worker" IN (0, 1))',
        ),
        defaultValue: const Constant(false),
      );
  static const VerificationMeta _attestationTookRecommendedTestsMeta =
      const VerificationMeta('attestationTookRecommendedTests');
  @override
  late final GeneratedColumn<bool> attestationTookRecommendedTests =
      GeneratedColumn<bool>(
        'attestation_took_recommended_tests',
        aliasedName,
        false,
        type: DriftSqlType.bool,
        requiredDuringInsert: false,
        defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("attestation_took_recommended_tests" IN (0, 1))',
        ),
        defaultValue: const Constant(false),
      );
  static const VerificationMeta _attestationAccurateSummaryMeta =
      const VerificationMeta('attestationAccurateSummary');
  @override
  late final GeneratedColumn<bool> attestationAccurateSummary =
      GeneratedColumn<bool>(
        'attestation_accurate_summary',
        aliasedName,
        false,
        type: DriftSqlType.bool,
        requiredDuringInsert: false,
        defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("attestation_accurate_summary" IN (0, 1))',
        ),
        defaultValue: const Constant(false),
      );
  static const VerificationMeta _attestationAcceptedAtMeta =
      const VerificationMeta('attestationAcceptedAt');
  @override
  late final GeneratedColumn<DateTime> attestationAcceptedAt =
      GeneratedColumn<DateTime>(
        'attestation_accepted_at',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    documentId,
    userId,
    fileName,
    filePath,
    fileSizeBytes,
    testDate,
    healthcareVisitDate,
    testResultsJson,
    attestationSawHealthcareWorker,
    attestationTookRecommendedTests,
    attestationAccurateSummary,
    attestationAcceptedAt,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'std_test_documents';
  @override
  VerificationContext validateIntegrity(
    Insertable<StdTestDocument> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('document_id')) {
      context.handle(
        _documentIdMeta,
        documentId.isAcceptableOrUnknown(data['document_id']!, _documentIdMeta),
      );
    }
    if (data.containsKey('user_id')) {
      context.handle(
        _userIdMeta,
        userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta),
      );
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('file_name')) {
      context.handle(
        _fileNameMeta,
        fileName.isAcceptableOrUnknown(data['file_name']!, _fileNameMeta),
      );
    } else if (isInserting) {
      context.missing(_fileNameMeta);
    }
    if (data.containsKey('file_path')) {
      context.handle(
        _filePathMeta,
        filePath.isAcceptableOrUnknown(data['file_path']!, _filePathMeta),
      );
    } else if (isInserting) {
      context.missing(_filePathMeta);
    }
    if (data.containsKey('file_size_bytes')) {
      context.handle(
        _fileSizeBytesMeta,
        fileSizeBytes.isAcceptableOrUnknown(
          data['file_size_bytes']!,
          _fileSizeBytesMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_fileSizeBytesMeta);
    }
    if (data.containsKey('test_date')) {
      context.handle(
        _testDateMeta,
        testDate.isAcceptableOrUnknown(data['test_date']!, _testDateMeta),
      );
    } else if (isInserting) {
      context.missing(_testDateMeta);
    }
    if (data.containsKey('healthcare_visit_date')) {
      context.handle(
        _healthcareVisitDateMeta,
        healthcareVisitDate.isAcceptableOrUnknown(
          data['healthcare_visit_date']!,
          _healthcareVisitDateMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_healthcareVisitDateMeta);
    }
    if (data.containsKey('test_results_json')) {
      context.handle(
        _testResultsJsonMeta,
        testResultsJson.isAcceptableOrUnknown(
          data['test_results_json']!,
          _testResultsJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_testResultsJsonMeta);
    }
    if (data.containsKey('attestation_saw_healthcare_worker')) {
      context.handle(
        _attestationSawHealthcareWorkerMeta,
        attestationSawHealthcareWorker.isAcceptableOrUnknown(
          data['attestation_saw_healthcare_worker']!,
          _attestationSawHealthcareWorkerMeta,
        ),
      );
    }
    if (data.containsKey('attestation_took_recommended_tests')) {
      context.handle(
        _attestationTookRecommendedTestsMeta,
        attestationTookRecommendedTests.isAcceptableOrUnknown(
          data['attestation_took_recommended_tests']!,
          _attestationTookRecommendedTestsMeta,
        ),
      );
    }
    if (data.containsKey('attestation_accurate_summary')) {
      context.handle(
        _attestationAccurateSummaryMeta,
        attestationAccurateSummary.isAcceptableOrUnknown(
          data['attestation_accurate_summary']!,
          _attestationAccurateSummaryMeta,
        ),
      );
    }
    if (data.containsKey('attestation_accepted_at')) {
      context.handle(
        _attestationAcceptedAtMeta,
        attestationAcceptedAt.isAcceptableOrUnknown(
          data['attestation_accepted_at']!,
          _attestationAcceptedAtMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {documentId};
  @override
  StdTestDocument map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return StdTestDocument(
      documentId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}document_id'],
      )!,
      userId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_id'],
      )!,
      fileName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}file_name'],
      )!,
      filePath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}file_path'],
      )!,
      fileSizeBytes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}file_size_bytes'],
      )!,
      testDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}test_date'],
      )!,
      healthcareVisitDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}healthcare_visit_date'],
      )!,
      testResultsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}test_results_json'],
      )!,
      attestationSawHealthcareWorker: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}attestation_saw_healthcare_worker'],
      )!,
      attestationTookRecommendedTests: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}attestation_took_recommended_tests'],
      )!,
      attestationAccurateSummary: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}attestation_accurate_summary'],
      )!,
      attestationAcceptedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}attestation_accepted_at'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $StdTestDocumentsTable createAlias(String alias) {
    return $StdTestDocumentsTable(attachedDatabase, alias);
  }
}

class StdTestDocument extends DataClass implements Insertable<StdTestDocument> {
  final int documentId;
  final String userId;
  final String fileName;
  final String filePath;
  final int fileSizeBytes;
  final DateTime testDate;
  final DateTime healthcareVisitDate;
  final String testResultsJson;
  final bool attestationSawHealthcareWorker;
  final bool attestationTookRecommendedTests;
  final bool attestationAccurateSummary;
  final DateTime? attestationAcceptedAt;
  final DateTime createdAt;
  final DateTime updatedAt;
  const StdTestDocument({
    required this.documentId,
    required this.userId,
    required this.fileName,
    required this.filePath,
    required this.fileSizeBytes,
    required this.testDate,
    required this.healthcareVisitDate,
    required this.testResultsJson,
    required this.attestationSawHealthcareWorker,
    required this.attestationTookRecommendedTests,
    required this.attestationAccurateSummary,
    this.attestationAcceptedAt,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['document_id'] = Variable<int>(documentId);
    map['user_id'] = Variable<String>(userId);
    map['file_name'] = Variable<String>(fileName);
    map['file_path'] = Variable<String>(filePath);
    map['file_size_bytes'] = Variable<int>(fileSizeBytes);
    map['test_date'] = Variable<DateTime>(testDate);
    map['healthcare_visit_date'] = Variable<DateTime>(healthcareVisitDate);
    map['test_results_json'] = Variable<String>(testResultsJson);
    map['attestation_saw_healthcare_worker'] = Variable<bool>(
      attestationSawHealthcareWorker,
    );
    map['attestation_took_recommended_tests'] = Variable<bool>(
      attestationTookRecommendedTests,
    );
    map['attestation_accurate_summary'] = Variable<bool>(
      attestationAccurateSummary,
    );
    if (!nullToAbsent || attestationAcceptedAt != null) {
      map['attestation_accepted_at'] = Variable<DateTime>(
        attestationAcceptedAt,
      );
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  StdTestDocumentsCompanion toCompanion(bool nullToAbsent) {
    return StdTestDocumentsCompanion(
      documentId: Value(documentId),
      userId: Value(userId),
      fileName: Value(fileName),
      filePath: Value(filePath),
      fileSizeBytes: Value(fileSizeBytes),
      testDate: Value(testDate),
      healthcareVisitDate: Value(healthcareVisitDate),
      testResultsJson: Value(testResultsJson),
      attestationSawHealthcareWorker: Value(attestationSawHealthcareWorker),
      attestationTookRecommendedTests: Value(attestationTookRecommendedTests),
      attestationAccurateSummary: Value(attestationAccurateSummary),
      attestationAcceptedAt: attestationAcceptedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(attestationAcceptedAt),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory StdTestDocument.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return StdTestDocument(
      documentId: serializer.fromJson<int>(json['documentId']),
      userId: serializer.fromJson<String>(json['userId']),
      fileName: serializer.fromJson<String>(json['fileName']),
      filePath: serializer.fromJson<String>(json['filePath']),
      fileSizeBytes: serializer.fromJson<int>(json['fileSizeBytes']),
      testDate: serializer.fromJson<DateTime>(json['testDate']),
      healthcareVisitDate: serializer.fromJson<DateTime>(
        json['healthcareVisitDate'],
      ),
      testResultsJson: serializer.fromJson<String>(json['testResultsJson']),
      attestationSawHealthcareWorker: serializer.fromJson<bool>(
        json['attestationSawHealthcareWorker'],
      ),
      attestationTookRecommendedTests: serializer.fromJson<bool>(
        json['attestationTookRecommendedTests'],
      ),
      attestationAccurateSummary: serializer.fromJson<bool>(
        json['attestationAccurateSummary'],
      ),
      attestationAcceptedAt: serializer.fromJson<DateTime?>(
        json['attestationAcceptedAt'],
      ),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'documentId': serializer.toJson<int>(documentId),
      'userId': serializer.toJson<String>(userId),
      'fileName': serializer.toJson<String>(fileName),
      'filePath': serializer.toJson<String>(filePath),
      'fileSizeBytes': serializer.toJson<int>(fileSizeBytes),
      'testDate': serializer.toJson<DateTime>(testDate),
      'healthcareVisitDate': serializer.toJson<DateTime>(healthcareVisitDate),
      'testResultsJson': serializer.toJson<String>(testResultsJson),
      'attestationSawHealthcareWorker': serializer.toJson<bool>(
        attestationSawHealthcareWorker,
      ),
      'attestationTookRecommendedTests': serializer.toJson<bool>(
        attestationTookRecommendedTests,
      ),
      'attestationAccurateSummary': serializer.toJson<bool>(
        attestationAccurateSummary,
      ),
      'attestationAcceptedAt': serializer.toJson<DateTime?>(
        attestationAcceptedAt,
      ),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  StdTestDocument copyWith({
    int? documentId,
    String? userId,
    String? fileName,
    String? filePath,
    int? fileSizeBytes,
    DateTime? testDate,
    DateTime? healthcareVisitDate,
    String? testResultsJson,
    bool? attestationSawHealthcareWorker,
    bool? attestationTookRecommendedTests,
    bool? attestationAccurateSummary,
    Value<DateTime?> attestationAcceptedAt = const Value.absent(),
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => StdTestDocument(
    documentId: documentId ?? this.documentId,
    userId: userId ?? this.userId,
    fileName: fileName ?? this.fileName,
    filePath: filePath ?? this.filePath,
    fileSizeBytes: fileSizeBytes ?? this.fileSizeBytes,
    testDate: testDate ?? this.testDate,
    healthcareVisitDate: healthcareVisitDate ?? this.healthcareVisitDate,
    testResultsJson: testResultsJson ?? this.testResultsJson,
    attestationSawHealthcareWorker:
        attestationSawHealthcareWorker ?? this.attestationSawHealthcareWorker,
    attestationTookRecommendedTests:
        attestationTookRecommendedTests ?? this.attestationTookRecommendedTests,
    attestationAccurateSummary:
        attestationAccurateSummary ?? this.attestationAccurateSummary,
    attestationAcceptedAt: attestationAcceptedAt.present
        ? attestationAcceptedAt.value
        : this.attestationAcceptedAt,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  StdTestDocument copyWithCompanion(StdTestDocumentsCompanion data) {
    return StdTestDocument(
      documentId: data.documentId.present
          ? data.documentId.value
          : this.documentId,
      userId: data.userId.present ? data.userId.value : this.userId,
      fileName: data.fileName.present ? data.fileName.value : this.fileName,
      filePath: data.filePath.present ? data.filePath.value : this.filePath,
      fileSizeBytes: data.fileSizeBytes.present
          ? data.fileSizeBytes.value
          : this.fileSizeBytes,
      testDate: data.testDate.present ? data.testDate.value : this.testDate,
      healthcareVisitDate: data.healthcareVisitDate.present
          ? data.healthcareVisitDate.value
          : this.healthcareVisitDate,
      testResultsJson: data.testResultsJson.present
          ? data.testResultsJson.value
          : this.testResultsJson,
      attestationSawHealthcareWorker:
          data.attestationSawHealthcareWorker.present
          ? data.attestationSawHealthcareWorker.value
          : this.attestationSawHealthcareWorker,
      attestationTookRecommendedTests:
          data.attestationTookRecommendedTests.present
          ? data.attestationTookRecommendedTests.value
          : this.attestationTookRecommendedTests,
      attestationAccurateSummary: data.attestationAccurateSummary.present
          ? data.attestationAccurateSummary.value
          : this.attestationAccurateSummary,
      attestationAcceptedAt: data.attestationAcceptedAt.present
          ? data.attestationAcceptedAt.value
          : this.attestationAcceptedAt,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('StdTestDocument(')
          ..write('documentId: $documentId, ')
          ..write('userId: $userId, ')
          ..write('fileName: $fileName, ')
          ..write('filePath: $filePath, ')
          ..write('fileSizeBytes: $fileSizeBytes, ')
          ..write('testDate: $testDate, ')
          ..write('healthcareVisitDate: $healthcareVisitDate, ')
          ..write('testResultsJson: $testResultsJson, ')
          ..write(
            'attestationSawHealthcareWorker: $attestationSawHealthcareWorker, ',
          )
          ..write(
            'attestationTookRecommendedTests: $attestationTookRecommendedTests, ',
          )
          ..write('attestationAccurateSummary: $attestationAccurateSummary, ')
          ..write('attestationAcceptedAt: $attestationAcceptedAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    documentId,
    userId,
    fileName,
    filePath,
    fileSizeBytes,
    testDate,
    healthcareVisitDate,
    testResultsJson,
    attestationSawHealthcareWorker,
    attestationTookRecommendedTests,
    attestationAccurateSummary,
    attestationAcceptedAt,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is StdTestDocument &&
          other.documentId == this.documentId &&
          other.userId == this.userId &&
          other.fileName == this.fileName &&
          other.filePath == this.filePath &&
          other.fileSizeBytes == this.fileSizeBytes &&
          other.testDate == this.testDate &&
          other.healthcareVisitDate == this.healthcareVisitDate &&
          other.testResultsJson == this.testResultsJson &&
          other.attestationSawHealthcareWorker ==
              this.attestationSawHealthcareWorker &&
          other.attestationTookRecommendedTests ==
              this.attestationTookRecommendedTests &&
          other.attestationAccurateSummary == this.attestationAccurateSummary &&
          other.attestationAcceptedAt == this.attestationAcceptedAt &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class StdTestDocumentsCompanion extends UpdateCompanion<StdTestDocument> {
  final Value<int> documentId;
  final Value<String> userId;
  final Value<String> fileName;
  final Value<String> filePath;
  final Value<int> fileSizeBytes;
  final Value<DateTime> testDate;
  final Value<DateTime> healthcareVisitDate;
  final Value<String> testResultsJson;
  final Value<bool> attestationSawHealthcareWorker;
  final Value<bool> attestationTookRecommendedTests;
  final Value<bool> attestationAccurateSummary;
  final Value<DateTime?> attestationAcceptedAt;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  const StdTestDocumentsCompanion({
    this.documentId = const Value.absent(),
    this.userId = const Value.absent(),
    this.fileName = const Value.absent(),
    this.filePath = const Value.absent(),
    this.fileSizeBytes = const Value.absent(),
    this.testDate = const Value.absent(),
    this.healthcareVisitDate = const Value.absent(),
    this.testResultsJson = const Value.absent(),
    this.attestationSawHealthcareWorker = const Value.absent(),
    this.attestationTookRecommendedTests = const Value.absent(),
    this.attestationAccurateSummary = const Value.absent(),
    this.attestationAcceptedAt = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  StdTestDocumentsCompanion.insert({
    this.documentId = const Value.absent(),
    required String userId,
    required String fileName,
    required String filePath,
    required int fileSizeBytes,
    required DateTime testDate,
    required DateTime healthcareVisitDate,
    required String testResultsJson,
    this.attestationSawHealthcareWorker = const Value.absent(),
    this.attestationTookRecommendedTests = const Value.absent(),
    this.attestationAccurateSummary = const Value.absent(),
    this.attestationAcceptedAt = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  }) : userId = Value(userId),
       fileName = Value(fileName),
       filePath = Value(filePath),
       fileSizeBytes = Value(fileSizeBytes),
       testDate = Value(testDate),
       healthcareVisitDate = Value(healthcareVisitDate),
       testResultsJson = Value(testResultsJson);
  static Insertable<StdTestDocument> custom({
    Expression<int>? documentId,
    Expression<String>? userId,
    Expression<String>? fileName,
    Expression<String>? filePath,
    Expression<int>? fileSizeBytes,
    Expression<DateTime>? testDate,
    Expression<DateTime>? healthcareVisitDate,
    Expression<String>? testResultsJson,
    Expression<bool>? attestationSawHealthcareWorker,
    Expression<bool>? attestationTookRecommendedTests,
    Expression<bool>? attestationAccurateSummary,
    Expression<DateTime>? attestationAcceptedAt,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (documentId != null) 'document_id': documentId,
      if (userId != null) 'user_id': userId,
      if (fileName != null) 'file_name': fileName,
      if (filePath != null) 'file_path': filePath,
      if (fileSizeBytes != null) 'file_size_bytes': fileSizeBytes,
      if (testDate != null) 'test_date': testDate,
      if (healthcareVisitDate != null)
        'healthcare_visit_date': healthcareVisitDate,
      if (testResultsJson != null) 'test_results_json': testResultsJson,
      if (attestationSawHealthcareWorker != null)
        'attestation_saw_healthcare_worker': attestationSawHealthcareWorker,
      if (attestationTookRecommendedTests != null)
        'attestation_took_recommended_tests': attestationTookRecommendedTests,
      if (attestationAccurateSummary != null)
        'attestation_accurate_summary': attestationAccurateSummary,
      if (attestationAcceptedAt != null)
        'attestation_accepted_at': attestationAcceptedAt,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  StdTestDocumentsCompanion copyWith({
    Value<int>? documentId,
    Value<String>? userId,
    Value<String>? fileName,
    Value<String>? filePath,
    Value<int>? fileSizeBytes,
    Value<DateTime>? testDate,
    Value<DateTime>? healthcareVisitDate,
    Value<String>? testResultsJson,
    Value<bool>? attestationSawHealthcareWorker,
    Value<bool>? attestationTookRecommendedTests,
    Value<bool>? attestationAccurateSummary,
    Value<DateTime?>? attestationAcceptedAt,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
  }) {
    return StdTestDocumentsCompanion(
      documentId: documentId ?? this.documentId,
      userId: userId ?? this.userId,
      fileName: fileName ?? this.fileName,
      filePath: filePath ?? this.filePath,
      fileSizeBytes: fileSizeBytes ?? this.fileSizeBytes,
      testDate: testDate ?? this.testDate,
      healthcareVisitDate: healthcareVisitDate ?? this.healthcareVisitDate,
      testResultsJson: testResultsJson ?? this.testResultsJson,
      attestationSawHealthcareWorker:
          attestationSawHealthcareWorker ?? this.attestationSawHealthcareWorker,
      attestationTookRecommendedTests:
          attestationTookRecommendedTests ??
          this.attestationTookRecommendedTests,
      attestationAccurateSummary:
          attestationAccurateSummary ?? this.attestationAccurateSummary,
      attestationAcceptedAt:
          attestationAcceptedAt ?? this.attestationAcceptedAt,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (documentId.present) {
      map['document_id'] = Variable<int>(documentId.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (fileName.present) {
      map['file_name'] = Variable<String>(fileName.value);
    }
    if (filePath.present) {
      map['file_path'] = Variable<String>(filePath.value);
    }
    if (fileSizeBytes.present) {
      map['file_size_bytes'] = Variable<int>(fileSizeBytes.value);
    }
    if (testDate.present) {
      map['test_date'] = Variable<DateTime>(testDate.value);
    }
    if (healthcareVisitDate.present) {
      map['healthcare_visit_date'] = Variable<DateTime>(
        healthcareVisitDate.value,
      );
    }
    if (testResultsJson.present) {
      map['test_results_json'] = Variable<String>(testResultsJson.value);
    }
    if (attestationSawHealthcareWorker.present) {
      map['attestation_saw_healthcare_worker'] = Variable<bool>(
        attestationSawHealthcareWorker.value,
      );
    }
    if (attestationTookRecommendedTests.present) {
      map['attestation_took_recommended_tests'] = Variable<bool>(
        attestationTookRecommendedTests.value,
      );
    }
    if (attestationAccurateSummary.present) {
      map['attestation_accurate_summary'] = Variable<bool>(
        attestationAccurateSummary.value,
      );
    }
    if (attestationAcceptedAt.present) {
      map['attestation_accepted_at'] = Variable<DateTime>(
        attestationAcceptedAt.value,
      );
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('StdTestDocumentsCompanion(')
          ..write('documentId: $documentId, ')
          ..write('userId: $userId, ')
          ..write('fileName: $fileName, ')
          ..write('filePath: $filePath, ')
          ..write('fileSizeBytes: $fileSizeBytes, ')
          ..write('testDate: $testDate, ')
          ..write('healthcareVisitDate: $healthcareVisitDate, ')
          ..write('testResultsJson: $testResultsJson, ')
          ..write(
            'attestationSawHealthcareWorker: $attestationSawHealthcareWorker, ',
          )
          ..write(
            'attestationTookRecommendedTests: $attestationTookRecommendedTests, ',
          )
          ..write('attestationAccurateSummary: $attestationAccurateSummary, ')
          ..write('attestationAcceptedAt: $attestationAcceptedAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $StdTestReminderSettingsTable extends StdTestReminderSettings
    with TableInfo<$StdTestReminderSettingsTable, StdTestReminderSetting> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $StdTestReminderSettingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _settingIdMeta = const VerificationMeta(
    'settingId',
  );
  @override
  late final GeneratedColumn<int> settingId = GeneratedColumn<int>(
    'setting_id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
    'user_id',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 8,
      maxTextLength: 64,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _reminderEnabledMeta = const VerificationMeta(
    'reminderEnabled',
  );
  @override
  late final GeneratedColumn<bool> reminderEnabled = GeneratedColumn<bool>(
    'reminder_enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("reminder_enabled" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _reminderFrequencyDaysMeta =
      const VerificationMeta('reminderFrequencyDays');
  @override
  late final GeneratedColumn<int> reminderFrequencyDays = GeneratedColumn<int>(
    'reminder_frequency_days',
    aliasedName,
    false,
    check: () => const CustomExpression('reminder_frequency_days >= 1'),
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(90),
  );
  static const VerificationMeta _lastReminderSentMeta = const VerificationMeta(
    'lastReminderSent',
  );
  @override
  late final GeneratedColumn<DateTime> lastReminderSent =
      GeneratedColumn<DateTime>(
        'last_reminder_sent',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _nextReminderDateMeta = const VerificationMeta(
    'nextReminderDate',
  );
  @override
  late final GeneratedColumn<DateTime> nextReminderDate =
      GeneratedColumn<DateTime>(
        'next_reminder_date',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    settingId,
    userId,
    reminderEnabled,
    reminderFrequencyDays,
    lastReminderSent,
    nextReminderDate,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'std_test_reminder_settings';
  @override
  VerificationContext validateIntegrity(
    Insertable<StdTestReminderSetting> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('setting_id')) {
      context.handle(
        _settingIdMeta,
        settingId.isAcceptableOrUnknown(data['setting_id']!, _settingIdMeta),
      );
    }
    if (data.containsKey('user_id')) {
      context.handle(
        _userIdMeta,
        userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta),
      );
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('reminder_enabled')) {
      context.handle(
        _reminderEnabledMeta,
        reminderEnabled.isAcceptableOrUnknown(
          data['reminder_enabled']!,
          _reminderEnabledMeta,
        ),
      );
    }
    if (data.containsKey('reminder_frequency_days')) {
      context.handle(
        _reminderFrequencyDaysMeta,
        reminderFrequencyDays.isAcceptableOrUnknown(
          data['reminder_frequency_days']!,
          _reminderFrequencyDaysMeta,
        ),
      );
    }
    if (data.containsKey('last_reminder_sent')) {
      context.handle(
        _lastReminderSentMeta,
        lastReminderSent.isAcceptableOrUnknown(
          data['last_reminder_sent']!,
          _lastReminderSentMeta,
        ),
      );
    }
    if (data.containsKey('next_reminder_date')) {
      context.handle(
        _nextReminderDateMeta,
        nextReminderDate.isAcceptableOrUnknown(
          data['next_reminder_date']!,
          _nextReminderDateMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {settingId};
  @override
  StdTestReminderSetting map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return StdTestReminderSetting(
      settingId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}setting_id'],
      )!,
      userId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_id'],
      )!,
      reminderEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}reminder_enabled'],
      )!,
      reminderFrequencyDays: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}reminder_frequency_days'],
      )!,
      lastReminderSent: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_reminder_sent'],
      ),
      nextReminderDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}next_reminder_date'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $StdTestReminderSettingsTable createAlias(String alias) {
    return $StdTestReminderSettingsTable(attachedDatabase, alias);
  }
}

class StdTestReminderSetting extends DataClass
    implements Insertable<StdTestReminderSetting> {
  final int settingId;
  final String userId;
  final bool reminderEnabled;
  final int reminderFrequencyDays;
  final DateTime? lastReminderSent;
  final DateTime? nextReminderDate;
  final DateTime createdAt;
  final DateTime updatedAt;
  const StdTestReminderSetting({
    required this.settingId,
    required this.userId,
    required this.reminderEnabled,
    required this.reminderFrequencyDays,
    this.lastReminderSent,
    this.nextReminderDate,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['setting_id'] = Variable<int>(settingId);
    map['user_id'] = Variable<String>(userId);
    map['reminder_enabled'] = Variable<bool>(reminderEnabled);
    map['reminder_frequency_days'] = Variable<int>(reminderFrequencyDays);
    if (!nullToAbsent || lastReminderSent != null) {
      map['last_reminder_sent'] = Variable<DateTime>(lastReminderSent);
    }
    if (!nullToAbsent || nextReminderDate != null) {
      map['next_reminder_date'] = Variable<DateTime>(nextReminderDate);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  StdTestReminderSettingsCompanion toCompanion(bool nullToAbsent) {
    return StdTestReminderSettingsCompanion(
      settingId: Value(settingId),
      userId: Value(userId),
      reminderEnabled: Value(reminderEnabled),
      reminderFrequencyDays: Value(reminderFrequencyDays),
      lastReminderSent: lastReminderSent == null && nullToAbsent
          ? const Value.absent()
          : Value(lastReminderSent),
      nextReminderDate: nextReminderDate == null && nullToAbsent
          ? const Value.absent()
          : Value(nextReminderDate),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory StdTestReminderSetting.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return StdTestReminderSetting(
      settingId: serializer.fromJson<int>(json['settingId']),
      userId: serializer.fromJson<String>(json['userId']),
      reminderEnabled: serializer.fromJson<bool>(json['reminderEnabled']),
      reminderFrequencyDays: serializer.fromJson<int>(
        json['reminderFrequencyDays'],
      ),
      lastReminderSent: serializer.fromJson<DateTime?>(
        json['lastReminderSent'],
      ),
      nextReminderDate: serializer.fromJson<DateTime?>(
        json['nextReminderDate'],
      ),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'settingId': serializer.toJson<int>(settingId),
      'userId': serializer.toJson<String>(userId),
      'reminderEnabled': serializer.toJson<bool>(reminderEnabled),
      'reminderFrequencyDays': serializer.toJson<int>(reminderFrequencyDays),
      'lastReminderSent': serializer.toJson<DateTime?>(lastReminderSent),
      'nextReminderDate': serializer.toJson<DateTime?>(nextReminderDate),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  StdTestReminderSetting copyWith({
    int? settingId,
    String? userId,
    bool? reminderEnabled,
    int? reminderFrequencyDays,
    Value<DateTime?> lastReminderSent = const Value.absent(),
    Value<DateTime?> nextReminderDate = const Value.absent(),
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => StdTestReminderSetting(
    settingId: settingId ?? this.settingId,
    userId: userId ?? this.userId,
    reminderEnabled: reminderEnabled ?? this.reminderEnabled,
    reminderFrequencyDays: reminderFrequencyDays ?? this.reminderFrequencyDays,
    lastReminderSent: lastReminderSent.present
        ? lastReminderSent.value
        : this.lastReminderSent,
    nextReminderDate: nextReminderDate.present
        ? nextReminderDate.value
        : this.nextReminderDate,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  StdTestReminderSetting copyWithCompanion(
    StdTestReminderSettingsCompanion data,
  ) {
    return StdTestReminderSetting(
      settingId: data.settingId.present ? data.settingId.value : this.settingId,
      userId: data.userId.present ? data.userId.value : this.userId,
      reminderEnabled: data.reminderEnabled.present
          ? data.reminderEnabled.value
          : this.reminderEnabled,
      reminderFrequencyDays: data.reminderFrequencyDays.present
          ? data.reminderFrequencyDays.value
          : this.reminderFrequencyDays,
      lastReminderSent: data.lastReminderSent.present
          ? data.lastReminderSent.value
          : this.lastReminderSent,
      nextReminderDate: data.nextReminderDate.present
          ? data.nextReminderDate.value
          : this.nextReminderDate,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('StdTestReminderSetting(')
          ..write('settingId: $settingId, ')
          ..write('userId: $userId, ')
          ..write('reminderEnabled: $reminderEnabled, ')
          ..write('reminderFrequencyDays: $reminderFrequencyDays, ')
          ..write('lastReminderSent: $lastReminderSent, ')
          ..write('nextReminderDate: $nextReminderDate, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    settingId,
    userId,
    reminderEnabled,
    reminderFrequencyDays,
    lastReminderSent,
    nextReminderDate,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is StdTestReminderSetting &&
          other.settingId == this.settingId &&
          other.userId == this.userId &&
          other.reminderEnabled == this.reminderEnabled &&
          other.reminderFrequencyDays == this.reminderFrequencyDays &&
          other.lastReminderSent == this.lastReminderSent &&
          other.nextReminderDate == this.nextReminderDate &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class StdTestReminderSettingsCompanion
    extends UpdateCompanion<StdTestReminderSetting> {
  final Value<int> settingId;
  final Value<String> userId;
  final Value<bool> reminderEnabled;
  final Value<int> reminderFrequencyDays;
  final Value<DateTime?> lastReminderSent;
  final Value<DateTime?> nextReminderDate;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  const StdTestReminderSettingsCompanion({
    this.settingId = const Value.absent(),
    this.userId = const Value.absent(),
    this.reminderEnabled = const Value.absent(),
    this.reminderFrequencyDays = const Value.absent(),
    this.lastReminderSent = const Value.absent(),
    this.nextReminderDate = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  StdTestReminderSettingsCompanion.insert({
    this.settingId = const Value.absent(),
    required String userId,
    this.reminderEnabled = const Value.absent(),
    this.reminderFrequencyDays = const Value.absent(),
    this.lastReminderSent = const Value.absent(),
    this.nextReminderDate = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  }) : userId = Value(userId);
  static Insertable<StdTestReminderSetting> custom({
    Expression<int>? settingId,
    Expression<String>? userId,
    Expression<bool>? reminderEnabled,
    Expression<int>? reminderFrequencyDays,
    Expression<DateTime>? lastReminderSent,
    Expression<DateTime>? nextReminderDate,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (settingId != null) 'setting_id': settingId,
      if (userId != null) 'user_id': userId,
      if (reminderEnabled != null) 'reminder_enabled': reminderEnabled,
      if (reminderFrequencyDays != null)
        'reminder_frequency_days': reminderFrequencyDays,
      if (lastReminderSent != null) 'last_reminder_sent': lastReminderSent,
      if (nextReminderDate != null) 'next_reminder_date': nextReminderDate,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  StdTestReminderSettingsCompanion copyWith({
    Value<int>? settingId,
    Value<String>? userId,
    Value<bool>? reminderEnabled,
    Value<int>? reminderFrequencyDays,
    Value<DateTime?>? lastReminderSent,
    Value<DateTime?>? nextReminderDate,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
  }) {
    return StdTestReminderSettingsCompanion(
      settingId: settingId ?? this.settingId,
      userId: userId ?? this.userId,
      reminderEnabled: reminderEnabled ?? this.reminderEnabled,
      reminderFrequencyDays:
          reminderFrequencyDays ?? this.reminderFrequencyDays,
      lastReminderSent: lastReminderSent ?? this.lastReminderSent,
      nextReminderDate: nextReminderDate ?? this.nextReminderDate,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (settingId.present) {
      map['setting_id'] = Variable<int>(settingId.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (reminderEnabled.present) {
      map['reminder_enabled'] = Variable<bool>(reminderEnabled.value);
    }
    if (reminderFrequencyDays.present) {
      map['reminder_frequency_days'] = Variable<int>(
        reminderFrequencyDays.value,
      );
    }
    if (lastReminderSent.present) {
      map['last_reminder_sent'] = Variable<DateTime>(lastReminderSent.value);
    }
    if (nextReminderDate.present) {
      map['next_reminder_date'] = Variable<DateTime>(nextReminderDate.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('StdTestReminderSettingsCompanion(')
          ..write('settingId: $settingId, ')
          ..write('userId: $userId, ')
          ..write('reminderEnabled: $reminderEnabled, ')
          ..write('reminderFrequencyDays: $reminderFrequencyDays, ')
          ..write('lastReminderSent: $lastReminderSent, ')
          ..write('nextReminderDate: $nextReminderDate, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $ProceptivityStatesTable extends ProceptivityStates
    with TableInfo<$ProceptivityStatesTable, ProceptivityState> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ProceptivityStatesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _stateIdMeta = const VerificationMeta(
    'stateId',
  );
  @override
  late final GeneratedColumn<int> stateId = GeneratedColumn<int>(
    'state_id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _partnerIdMeta = const VerificationMeta(
    'partnerId',
  );
  @override
  late final GeneratedColumn<int> partnerId = GeneratedColumn<int>(
    'partner_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _myStatusMeta = const VerificationMeta(
    'myStatus',
  );
  @override
  late final GeneratedColumn<String> myStatus = GeneratedColumn<String>(
    'my_status',
    aliasedName,
    false,
    check: () => const CustomExpression(
      "my_status IN ('dark_green','light_green','yellow','red')",
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('red'),
  );
  static const VerificationMeta _myStatusModeMeta = const VerificationMeta(
    'myStatusMode',
  );
  @override
  late final GeneratedColumn<String> myStatusMode = GeneratedColumn<String>(
    'my_status_mode',
    aliasedName,
    false,
    check: () =>
        const CustomExpression("my_status_mode IN ('manual','schedule')"),
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('manual'),
  );
  static const VerificationMeta _manualExpiresAtMeta = const VerificationMeta(
    'manualExpiresAt',
  );
  @override
  late final GeneratedColumn<String> manualExpiresAt = GeneratedColumn<String>(
    'manual_expires_at',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _myStatusUpdatedAtMeta = const VerificationMeta(
    'myStatusUpdatedAt',
  );
  @override
  late final GeneratedColumn<String> myStatusUpdatedAt =
      GeneratedColumn<String>(
        'my_status_updated_at',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _partnerStatusMeta = const VerificationMeta(
    'partnerStatus',
  );
  @override
  late final GeneratedColumn<String> partnerStatus = GeneratedColumn<String>(
    'partner_status',
    aliasedName,
    true,
    check: () => const CustomExpression(
      "partner_status IS NULL OR partner_status IN "
      "('dark_green','light_green','yellow','red')",
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _partnerStatusUpdatedAtMeta =
      const VerificationMeta('partnerStatusUpdatedAt');
  @override
  late final GeneratedColumn<String> partnerStatusUpdatedAt =
      GeneratedColumn<String>(
        'partner_status_updated_at',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _lastSuggestionAtMeta = const VerificationMeta(
    'lastSuggestionAt',
  );
  @override
  late final GeneratedColumn<String> lastSuggestionAt = GeneratedColumn<String>(
    'last_suggestion_at',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<String> createdAt = GeneratedColumn<String>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<String> updatedAt = GeneratedColumn<String>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    stateId,
    partnerId,
    myStatus,
    myStatusMode,
    manualExpiresAt,
    myStatusUpdatedAt,
    partnerStatus,
    partnerStatusUpdatedAt,
    lastSuggestionAt,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'proceptivity_states';
  @override
  VerificationContext validateIntegrity(
    Insertable<ProceptivityState> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('state_id')) {
      context.handle(
        _stateIdMeta,
        stateId.isAcceptableOrUnknown(data['state_id']!, _stateIdMeta),
      );
    }
    if (data.containsKey('partner_id')) {
      context.handle(
        _partnerIdMeta,
        partnerId.isAcceptableOrUnknown(data['partner_id']!, _partnerIdMeta),
      );
    } else if (isInserting) {
      context.missing(_partnerIdMeta);
    }
    if (data.containsKey('my_status')) {
      context.handle(
        _myStatusMeta,
        myStatus.isAcceptableOrUnknown(data['my_status']!, _myStatusMeta),
      );
    }
    if (data.containsKey('my_status_mode')) {
      context.handle(
        _myStatusModeMeta,
        myStatusMode.isAcceptableOrUnknown(
          data['my_status_mode']!,
          _myStatusModeMeta,
        ),
      );
    }
    if (data.containsKey('manual_expires_at')) {
      context.handle(
        _manualExpiresAtMeta,
        manualExpiresAt.isAcceptableOrUnknown(
          data['manual_expires_at']!,
          _manualExpiresAtMeta,
        ),
      );
    }
    if (data.containsKey('my_status_updated_at')) {
      context.handle(
        _myStatusUpdatedAtMeta,
        myStatusUpdatedAt.isAcceptableOrUnknown(
          data['my_status_updated_at']!,
          _myStatusUpdatedAtMeta,
        ),
      );
    }
    if (data.containsKey('partner_status')) {
      context.handle(
        _partnerStatusMeta,
        partnerStatus.isAcceptableOrUnknown(
          data['partner_status']!,
          _partnerStatusMeta,
        ),
      );
    }
    if (data.containsKey('partner_status_updated_at')) {
      context.handle(
        _partnerStatusUpdatedAtMeta,
        partnerStatusUpdatedAt.isAcceptableOrUnknown(
          data['partner_status_updated_at']!,
          _partnerStatusUpdatedAtMeta,
        ),
      );
    }
    if (data.containsKey('last_suggestion_at')) {
      context.handle(
        _lastSuggestionAtMeta,
        lastSuggestionAt.isAcceptableOrUnknown(
          data['last_suggestion_at']!,
          _lastSuggestionAtMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {stateId};
  @override
  ProceptivityState map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ProceptivityState(
      stateId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}state_id'],
      )!,
      partnerId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}partner_id'],
      )!,
      myStatus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}my_status'],
      )!,
      myStatusMode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}my_status_mode'],
      )!,
      manualExpiresAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}manual_expires_at'],
      ),
      myStatusUpdatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}my_status_updated_at'],
      ),
      partnerStatus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}partner_status'],
      ),
      partnerStatusUpdatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}partner_status_updated_at'],
      ),
      lastSuggestionAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_suggestion_at'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $ProceptivityStatesTable createAlias(String alias) {
    return $ProceptivityStatesTable(attachedDatabase, alias);
  }
}

class ProceptivityState extends DataClass
    implements Insertable<ProceptivityState> {
  final int stateId;
  final int partnerId;
  final String myStatus;
  final String myStatusMode;
  final String? manualExpiresAt;
  final String? myStatusUpdatedAt;
  final String? partnerStatus;
  final String? partnerStatusUpdatedAt;
  final String? lastSuggestionAt;
  final String createdAt;
  final String updatedAt;
  const ProceptivityState({
    required this.stateId,
    required this.partnerId,
    required this.myStatus,
    required this.myStatusMode,
    this.manualExpiresAt,
    this.myStatusUpdatedAt,
    this.partnerStatus,
    this.partnerStatusUpdatedAt,
    this.lastSuggestionAt,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['state_id'] = Variable<int>(stateId);
    map['partner_id'] = Variable<int>(partnerId);
    map['my_status'] = Variable<String>(myStatus);
    map['my_status_mode'] = Variable<String>(myStatusMode);
    if (!nullToAbsent || manualExpiresAt != null) {
      map['manual_expires_at'] = Variable<String>(manualExpiresAt);
    }
    if (!nullToAbsent || myStatusUpdatedAt != null) {
      map['my_status_updated_at'] = Variable<String>(myStatusUpdatedAt);
    }
    if (!nullToAbsent || partnerStatus != null) {
      map['partner_status'] = Variable<String>(partnerStatus);
    }
    if (!nullToAbsent || partnerStatusUpdatedAt != null) {
      map['partner_status_updated_at'] = Variable<String>(
        partnerStatusUpdatedAt,
      );
    }
    if (!nullToAbsent || lastSuggestionAt != null) {
      map['last_suggestion_at'] = Variable<String>(lastSuggestionAt);
    }
    map['created_at'] = Variable<String>(createdAt);
    map['updated_at'] = Variable<String>(updatedAt);
    return map;
  }

  ProceptivityStatesCompanion toCompanion(bool nullToAbsent) {
    return ProceptivityStatesCompanion(
      stateId: Value(stateId),
      partnerId: Value(partnerId),
      myStatus: Value(myStatus),
      myStatusMode: Value(myStatusMode),
      manualExpiresAt: manualExpiresAt == null && nullToAbsent
          ? const Value.absent()
          : Value(manualExpiresAt),
      myStatusUpdatedAt: myStatusUpdatedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(myStatusUpdatedAt),
      partnerStatus: partnerStatus == null && nullToAbsent
          ? const Value.absent()
          : Value(partnerStatus),
      partnerStatusUpdatedAt: partnerStatusUpdatedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(partnerStatusUpdatedAt),
      lastSuggestionAt: lastSuggestionAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastSuggestionAt),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory ProceptivityState.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ProceptivityState(
      stateId: serializer.fromJson<int>(json['stateId']),
      partnerId: serializer.fromJson<int>(json['partnerId']),
      myStatus: serializer.fromJson<String>(json['myStatus']),
      myStatusMode: serializer.fromJson<String>(json['myStatusMode']),
      manualExpiresAt: serializer.fromJson<String?>(json['manualExpiresAt']),
      myStatusUpdatedAt: serializer.fromJson<String?>(
        json['myStatusUpdatedAt'],
      ),
      partnerStatus: serializer.fromJson<String?>(json['partnerStatus']),
      partnerStatusUpdatedAt: serializer.fromJson<String?>(
        json['partnerStatusUpdatedAt'],
      ),
      lastSuggestionAt: serializer.fromJson<String?>(json['lastSuggestionAt']),
      createdAt: serializer.fromJson<String>(json['createdAt']),
      updatedAt: serializer.fromJson<String>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'stateId': serializer.toJson<int>(stateId),
      'partnerId': serializer.toJson<int>(partnerId),
      'myStatus': serializer.toJson<String>(myStatus),
      'myStatusMode': serializer.toJson<String>(myStatusMode),
      'manualExpiresAt': serializer.toJson<String?>(manualExpiresAt),
      'myStatusUpdatedAt': serializer.toJson<String?>(myStatusUpdatedAt),
      'partnerStatus': serializer.toJson<String?>(partnerStatus),
      'partnerStatusUpdatedAt': serializer.toJson<String?>(
        partnerStatusUpdatedAt,
      ),
      'lastSuggestionAt': serializer.toJson<String?>(lastSuggestionAt),
      'createdAt': serializer.toJson<String>(createdAt),
      'updatedAt': serializer.toJson<String>(updatedAt),
    };
  }

  ProceptivityState copyWith({
    int? stateId,
    int? partnerId,
    String? myStatus,
    String? myStatusMode,
    Value<String?> manualExpiresAt = const Value.absent(),
    Value<String?> myStatusUpdatedAt = const Value.absent(),
    Value<String?> partnerStatus = const Value.absent(),
    Value<String?> partnerStatusUpdatedAt = const Value.absent(),
    Value<String?> lastSuggestionAt = const Value.absent(),
    String? createdAt,
    String? updatedAt,
  }) => ProceptivityState(
    stateId: stateId ?? this.stateId,
    partnerId: partnerId ?? this.partnerId,
    myStatus: myStatus ?? this.myStatus,
    myStatusMode: myStatusMode ?? this.myStatusMode,
    manualExpiresAt: manualExpiresAt.present
        ? manualExpiresAt.value
        : this.manualExpiresAt,
    myStatusUpdatedAt: myStatusUpdatedAt.present
        ? myStatusUpdatedAt.value
        : this.myStatusUpdatedAt,
    partnerStatus: partnerStatus.present
        ? partnerStatus.value
        : this.partnerStatus,
    partnerStatusUpdatedAt: partnerStatusUpdatedAt.present
        ? partnerStatusUpdatedAt.value
        : this.partnerStatusUpdatedAt,
    lastSuggestionAt: lastSuggestionAt.present
        ? lastSuggestionAt.value
        : this.lastSuggestionAt,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  ProceptivityState copyWithCompanion(ProceptivityStatesCompanion data) {
    return ProceptivityState(
      stateId: data.stateId.present ? data.stateId.value : this.stateId,
      partnerId: data.partnerId.present ? data.partnerId.value : this.partnerId,
      myStatus: data.myStatus.present ? data.myStatus.value : this.myStatus,
      myStatusMode: data.myStatusMode.present
          ? data.myStatusMode.value
          : this.myStatusMode,
      manualExpiresAt: data.manualExpiresAt.present
          ? data.manualExpiresAt.value
          : this.manualExpiresAt,
      myStatusUpdatedAt: data.myStatusUpdatedAt.present
          ? data.myStatusUpdatedAt.value
          : this.myStatusUpdatedAt,
      partnerStatus: data.partnerStatus.present
          ? data.partnerStatus.value
          : this.partnerStatus,
      partnerStatusUpdatedAt: data.partnerStatusUpdatedAt.present
          ? data.partnerStatusUpdatedAt.value
          : this.partnerStatusUpdatedAt,
      lastSuggestionAt: data.lastSuggestionAt.present
          ? data.lastSuggestionAt.value
          : this.lastSuggestionAt,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ProceptivityState(')
          ..write('stateId: $stateId, ')
          ..write('partnerId: $partnerId, ')
          ..write('myStatus: $myStatus, ')
          ..write('myStatusMode: $myStatusMode, ')
          ..write('manualExpiresAt: $manualExpiresAt, ')
          ..write('myStatusUpdatedAt: $myStatusUpdatedAt, ')
          ..write('partnerStatus: $partnerStatus, ')
          ..write('partnerStatusUpdatedAt: $partnerStatusUpdatedAt, ')
          ..write('lastSuggestionAt: $lastSuggestionAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    stateId,
    partnerId,
    myStatus,
    myStatusMode,
    manualExpiresAt,
    myStatusUpdatedAt,
    partnerStatus,
    partnerStatusUpdatedAt,
    lastSuggestionAt,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ProceptivityState &&
          other.stateId == this.stateId &&
          other.partnerId == this.partnerId &&
          other.myStatus == this.myStatus &&
          other.myStatusMode == this.myStatusMode &&
          other.manualExpiresAt == this.manualExpiresAt &&
          other.myStatusUpdatedAt == this.myStatusUpdatedAt &&
          other.partnerStatus == this.partnerStatus &&
          other.partnerStatusUpdatedAt == this.partnerStatusUpdatedAt &&
          other.lastSuggestionAt == this.lastSuggestionAt &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class ProceptivityStatesCompanion extends UpdateCompanion<ProceptivityState> {
  final Value<int> stateId;
  final Value<int> partnerId;
  final Value<String> myStatus;
  final Value<String> myStatusMode;
  final Value<String?> manualExpiresAt;
  final Value<String?> myStatusUpdatedAt;
  final Value<String?> partnerStatus;
  final Value<String?> partnerStatusUpdatedAt;
  final Value<String?> lastSuggestionAt;
  final Value<String> createdAt;
  final Value<String> updatedAt;
  const ProceptivityStatesCompanion({
    this.stateId = const Value.absent(),
    this.partnerId = const Value.absent(),
    this.myStatus = const Value.absent(),
    this.myStatusMode = const Value.absent(),
    this.manualExpiresAt = const Value.absent(),
    this.myStatusUpdatedAt = const Value.absent(),
    this.partnerStatus = const Value.absent(),
    this.partnerStatusUpdatedAt = const Value.absent(),
    this.lastSuggestionAt = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  ProceptivityStatesCompanion.insert({
    this.stateId = const Value.absent(),
    required int partnerId,
    this.myStatus = const Value.absent(),
    this.myStatusMode = const Value.absent(),
    this.manualExpiresAt = const Value.absent(),
    this.myStatusUpdatedAt = const Value.absent(),
    this.partnerStatus = const Value.absent(),
    this.partnerStatusUpdatedAt = const Value.absent(),
    this.lastSuggestionAt = const Value.absent(),
    required String createdAt,
    required String updatedAt,
  }) : partnerId = Value(partnerId),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<ProceptivityState> custom({
    Expression<int>? stateId,
    Expression<int>? partnerId,
    Expression<String>? myStatus,
    Expression<String>? myStatusMode,
    Expression<String>? manualExpiresAt,
    Expression<String>? myStatusUpdatedAt,
    Expression<String>? partnerStatus,
    Expression<String>? partnerStatusUpdatedAt,
    Expression<String>? lastSuggestionAt,
    Expression<String>? createdAt,
    Expression<String>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (stateId != null) 'state_id': stateId,
      if (partnerId != null) 'partner_id': partnerId,
      if (myStatus != null) 'my_status': myStatus,
      if (myStatusMode != null) 'my_status_mode': myStatusMode,
      if (manualExpiresAt != null) 'manual_expires_at': manualExpiresAt,
      if (myStatusUpdatedAt != null) 'my_status_updated_at': myStatusUpdatedAt,
      if (partnerStatus != null) 'partner_status': partnerStatus,
      if (partnerStatusUpdatedAt != null)
        'partner_status_updated_at': partnerStatusUpdatedAt,
      if (lastSuggestionAt != null) 'last_suggestion_at': lastSuggestionAt,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  ProceptivityStatesCompanion copyWith({
    Value<int>? stateId,
    Value<int>? partnerId,
    Value<String>? myStatus,
    Value<String>? myStatusMode,
    Value<String?>? manualExpiresAt,
    Value<String?>? myStatusUpdatedAt,
    Value<String?>? partnerStatus,
    Value<String?>? partnerStatusUpdatedAt,
    Value<String?>? lastSuggestionAt,
    Value<String>? createdAt,
    Value<String>? updatedAt,
  }) {
    return ProceptivityStatesCompanion(
      stateId: stateId ?? this.stateId,
      partnerId: partnerId ?? this.partnerId,
      myStatus: myStatus ?? this.myStatus,
      myStatusMode: myStatusMode ?? this.myStatusMode,
      manualExpiresAt: manualExpiresAt ?? this.manualExpiresAt,
      myStatusUpdatedAt: myStatusUpdatedAt ?? this.myStatusUpdatedAt,
      partnerStatus: partnerStatus ?? this.partnerStatus,
      partnerStatusUpdatedAt:
          partnerStatusUpdatedAt ?? this.partnerStatusUpdatedAt,
      lastSuggestionAt: lastSuggestionAt ?? this.lastSuggestionAt,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (stateId.present) {
      map['state_id'] = Variable<int>(stateId.value);
    }
    if (partnerId.present) {
      map['partner_id'] = Variable<int>(partnerId.value);
    }
    if (myStatus.present) {
      map['my_status'] = Variable<String>(myStatus.value);
    }
    if (myStatusMode.present) {
      map['my_status_mode'] = Variable<String>(myStatusMode.value);
    }
    if (manualExpiresAt.present) {
      map['manual_expires_at'] = Variable<String>(manualExpiresAt.value);
    }
    if (myStatusUpdatedAt.present) {
      map['my_status_updated_at'] = Variable<String>(myStatusUpdatedAt.value);
    }
    if (partnerStatus.present) {
      map['partner_status'] = Variable<String>(partnerStatus.value);
    }
    if (partnerStatusUpdatedAt.present) {
      map['partner_status_updated_at'] = Variable<String>(
        partnerStatusUpdatedAt.value,
      );
    }
    if (lastSuggestionAt.present) {
      map['last_suggestion_at'] = Variable<String>(lastSuggestionAt.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<String>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<String>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ProceptivityStatesCompanion(')
          ..write('stateId: $stateId, ')
          ..write('partnerId: $partnerId, ')
          ..write('myStatus: $myStatus, ')
          ..write('myStatusMode: $myStatusMode, ')
          ..write('manualExpiresAt: $manualExpiresAt, ')
          ..write('myStatusUpdatedAt: $myStatusUpdatedAt, ')
          ..write('partnerStatus: $partnerStatus, ')
          ..write('partnerStatusUpdatedAt: $partnerStatusUpdatedAt, ')
          ..write('lastSuggestionAt: $lastSuggestionAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $ProceptivitySchedulesTable extends ProceptivitySchedules
    with TableInfo<$ProceptivitySchedulesTable, ProceptivitySchedule> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ProceptivitySchedulesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _scheduleIdMeta = const VerificationMeta(
    'scheduleId',
  );
  @override
  late final GeneratedColumn<int> scheduleId = GeneratedColumn<int>(
    'schedule_id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _partnerIdMeta = const VerificationMeta(
    'partnerId',
  );
  @override
  late final GeneratedColumn<int> partnerId = GeneratedColumn<int>(
    'partner_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dayOfWeekMeta = const VerificationMeta(
    'dayOfWeek',
  );
  @override
  late final GeneratedColumn<int> dayOfWeek = GeneratedColumn<int>(
    'day_of_week',
    aliasedName,
    false,
    check: () => const CustomExpression('day_of_week BETWEEN 0 AND 6'),
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _startMinuteMeta = const VerificationMeta(
    'startMinute',
  );
  @override
  late final GeneratedColumn<int> startMinute = GeneratedColumn<int>(
    'start_minute',
    aliasedName,
    false,
    check: () => const CustomExpression('start_minute BETWEEN 0 AND 1439'),
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _endMinuteMeta = const VerificationMeta(
    'endMinute',
  );
  @override
  late final GeneratedColumn<int> endMinute = GeneratedColumn<int>(
    'end_minute',
    aliasedName,
    false,
    check: () => const CustomExpression('end_minute BETWEEN 1 AND 1440'),
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _windowStatusMeta = const VerificationMeta(
    'windowStatus',
  );
  @override
  late final GeneratedColumn<String> windowStatus = GeneratedColumn<String>(
    'window_status',
    aliasedName,
    false,
    check: () =>
        const CustomExpression("window_status IN ('dark_green','light_green')"),
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('light_green'),
  );
  static const VerificationMeta _isActiveMeta = const VerificationMeta(
    'isActive',
  );
  @override
  late final GeneratedColumn<bool> isActive = GeneratedColumn<bool>(
    'is_active',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_active" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<String> createdAt = GeneratedColumn<String>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<String> updatedAt = GeneratedColumn<String>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    scheduleId,
    partnerId,
    dayOfWeek,
    startMinute,
    endMinute,
    windowStatus,
    isActive,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'proceptivity_schedules';
  @override
  VerificationContext validateIntegrity(
    Insertable<ProceptivitySchedule> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('schedule_id')) {
      context.handle(
        _scheduleIdMeta,
        scheduleId.isAcceptableOrUnknown(data['schedule_id']!, _scheduleIdMeta),
      );
    }
    if (data.containsKey('partner_id')) {
      context.handle(
        _partnerIdMeta,
        partnerId.isAcceptableOrUnknown(data['partner_id']!, _partnerIdMeta),
      );
    } else if (isInserting) {
      context.missing(_partnerIdMeta);
    }
    if (data.containsKey('day_of_week')) {
      context.handle(
        _dayOfWeekMeta,
        dayOfWeek.isAcceptableOrUnknown(data['day_of_week']!, _dayOfWeekMeta),
      );
    } else if (isInserting) {
      context.missing(_dayOfWeekMeta);
    }
    if (data.containsKey('start_minute')) {
      context.handle(
        _startMinuteMeta,
        startMinute.isAcceptableOrUnknown(
          data['start_minute']!,
          _startMinuteMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_startMinuteMeta);
    }
    if (data.containsKey('end_minute')) {
      context.handle(
        _endMinuteMeta,
        endMinute.isAcceptableOrUnknown(data['end_minute']!, _endMinuteMeta),
      );
    } else if (isInserting) {
      context.missing(_endMinuteMeta);
    }
    if (data.containsKey('window_status')) {
      context.handle(
        _windowStatusMeta,
        windowStatus.isAcceptableOrUnknown(
          data['window_status']!,
          _windowStatusMeta,
        ),
      );
    }
    if (data.containsKey('is_active')) {
      context.handle(
        _isActiveMeta,
        isActive.isAcceptableOrUnknown(data['is_active']!, _isActiveMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {scheduleId};
  @override
  ProceptivitySchedule map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ProceptivitySchedule(
      scheduleId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}schedule_id'],
      )!,
      partnerId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}partner_id'],
      )!,
      dayOfWeek: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}day_of_week'],
      )!,
      startMinute: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}start_minute'],
      )!,
      endMinute: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}end_minute'],
      )!,
      windowStatus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}window_status'],
      )!,
      isActive: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_active'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $ProceptivitySchedulesTable createAlias(String alias) {
    return $ProceptivitySchedulesTable(attachedDatabase, alias);
  }
}

class ProceptivitySchedule extends DataClass
    implements Insertable<ProceptivitySchedule> {
  final int scheduleId;
  final int partnerId;
  final int dayOfWeek;
  final int startMinute;
  final int endMinute;
  final String windowStatus;
  final bool isActive;
  final String createdAt;
  final String updatedAt;
  const ProceptivitySchedule({
    required this.scheduleId,
    required this.partnerId,
    required this.dayOfWeek,
    required this.startMinute,
    required this.endMinute,
    required this.windowStatus,
    required this.isActive,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['schedule_id'] = Variable<int>(scheduleId);
    map['partner_id'] = Variable<int>(partnerId);
    map['day_of_week'] = Variable<int>(dayOfWeek);
    map['start_minute'] = Variable<int>(startMinute);
    map['end_minute'] = Variable<int>(endMinute);
    map['window_status'] = Variable<String>(windowStatus);
    map['is_active'] = Variable<bool>(isActive);
    map['created_at'] = Variable<String>(createdAt);
    map['updated_at'] = Variable<String>(updatedAt);
    return map;
  }

  ProceptivitySchedulesCompanion toCompanion(bool nullToAbsent) {
    return ProceptivitySchedulesCompanion(
      scheduleId: Value(scheduleId),
      partnerId: Value(partnerId),
      dayOfWeek: Value(dayOfWeek),
      startMinute: Value(startMinute),
      endMinute: Value(endMinute),
      windowStatus: Value(windowStatus),
      isActive: Value(isActive),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory ProceptivitySchedule.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ProceptivitySchedule(
      scheduleId: serializer.fromJson<int>(json['scheduleId']),
      partnerId: serializer.fromJson<int>(json['partnerId']),
      dayOfWeek: serializer.fromJson<int>(json['dayOfWeek']),
      startMinute: serializer.fromJson<int>(json['startMinute']),
      endMinute: serializer.fromJson<int>(json['endMinute']),
      windowStatus: serializer.fromJson<String>(json['windowStatus']),
      isActive: serializer.fromJson<bool>(json['isActive']),
      createdAt: serializer.fromJson<String>(json['createdAt']),
      updatedAt: serializer.fromJson<String>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'scheduleId': serializer.toJson<int>(scheduleId),
      'partnerId': serializer.toJson<int>(partnerId),
      'dayOfWeek': serializer.toJson<int>(dayOfWeek),
      'startMinute': serializer.toJson<int>(startMinute),
      'endMinute': serializer.toJson<int>(endMinute),
      'windowStatus': serializer.toJson<String>(windowStatus),
      'isActive': serializer.toJson<bool>(isActive),
      'createdAt': serializer.toJson<String>(createdAt),
      'updatedAt': serializer.toJson<String>(updatedAt),
    };
  }

  ProceptivitySchedule copyWith({
    int? scheduleId,
    int? partnerId,
    int? dayOfWeek,
    int? startMinute,
    int? endMinute,
    String? windowStatus,
    bool? isActive,
    String? createdAt,
    String? updatedAt,
  }) => ProceptivitySchedule(
    scheduleId: scheduleId ?? this.scheduleId,
    partnerId: partnerId ?? this.partnerId,
    dayOfWeek: dayOfWeek ?? this.dayOfWeek,
    startMinute: startMinute ?? this.startMinute,
    endMinute: endMinute ?? this.endMinute,
    windowStatus: windowStatus ?? this.windowStatus,
    isActive: isActive ?? this.isActive,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  ProceptivitySchedule copyWithCompanion(ProceptivitySchedulesCompanion data) {
    return ProceptivitySchedule(
      scheduleId: data.scheduleId.present
          ? data.scheduleId.value
          : this.scheduleId,
      partnerId: data.partnerId.present ? data.partnerId.value : this.partnerId,
      dayOfWeek: data.dayOfWeek.present ? data.dayOfWeek.value : this.dayOfWeek,
      startMinute: data.startMinute.present
          ? data.startMinute.value
          : this.startMinute,
      endMinute: data.endMinute.present ? data.endMinute.value : this.endMinute,
      windowStatus: data.windowStatus.present
          ? data.windowStatus.value
          : this.windowStatus,
      isActive: data.isActive.present ? data.isActive.value : this.isActive,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ProceptivitySchedule(')
          ..write('scheduleId: $scheduleId, ')
          ..write('partnerId: $partnerId, ')
          ..write('dayOfWeek: $dayOfWeek, ')
          ..write('startMinute: $startMinute, ')
          ..write('endMinute: $endMinute, ')
          ..write('windowStatus: $windowStatus, ')
          ..write('isActive: $isActive, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    scheduleId,
    partnerId,
    dayOfWeek,
    startMinute,
    endMinute,
    windowStatus,
    isActive,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ProceptivitySchedule &&
          other.scheduleId == this.scheduleId &&
          other.partnerId == this.partnerId &&
          other.dayOfWeek == this.dayOfWeek &&
          other.startMinute == this.startMinute &&
          other.endMinute == this.endMinute &&
          other.windowStatus == this.windowStatus &&
          other.isActive == this.isActive &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class ProceptivitySchedulesCompanion
    extends UpdateCompanion<ProceptivitySchedule> {
  final Value<int> scheduleId;
  final Value<int> partnerId;
  final Value<int> dayOfWeek;
  final Value<int> startMinute;
  final Value<int> endMinute;
  final Value<String> windowStatus;
  final Value<bool> isActive;
  final Value<String> createdAt;
  final Value<String> updatedAt;
  const ProceptivitySchedulesCompanion({
    this.scheduleId = const Value.absent(),
    this.partnerId = const Value.absent(),
    this.dayOfWeek = const Value.absent(),
    this.startMinute = const Value.absent(),
    this.endMinute = const Value.absent(),
    this.windowStatus = const Value.absent(),
    this.isActive = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  ProceptivitySchedulesCompanion.insert({
    this.scheduleId = const Value.absent(),
    required int partnerId,
    required int dayOfWeek,
    required int startMinute,
    required int endMinute,
    this.windowStatus = const Value.absent(),
    this.isActive = const Value.absent(),
    required String createdAt,
    required String updatedAt,
  }) : partnerId = Value(partnerId),
       dayOfWeek = Value(dayOfWeek),
       startMinute = Value(startMinute),
       endMinute = Value(endMinute),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<ProceptivitySchedule> custom({
    Expression<int>? scheduleId,
    Expression<int>? partnerId,
    Expression<int>? dayOfWeek,
    Expression<int>? startMinute,
    Expression<int>? endMinute,
    Expression<String>? windowStatus,
    Expression<bool>? isActive,
    Expression<String>? createdAt,
    Expression<String>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (scheduleId != null) 'schedule_id': scheduleId,
      if (partnerId != null) 'partner_id': partnerId,
      if (dayOfWeek != null) 'day_of_week': dayOfWeek,
      if (startMinute != null) 'start_minute': startMinute,
      if (endMinute != null) 'end_minute': endMinute,
      if (windowStatus != null) 'window_status': windowStatus,
      if (isActive != null) 'is_active': isActive,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  ProceptivitySchedulesCompanion copyWith({
    Value<int>? scheduleId,
    Value<int>? partnerId,
    Value<int>? dayOfWeek,
    Value<int>? startMinute,
    Value<int>? endMinute,
    Value<String>? windowStatus,
    Value<bool>? isActive,
    Value<String>? createdAt,
    Value<String>? updatedAt,
  }) {
    return ProceptivitySchedulesCompanion(
      scheduleId: scheduleId ?? this.scheduleId,
      partnerId: partnerId ?? this.partnerId,
      dayOfWeek: dayOfWeek ?? this.dayOfWeek,
      startMinute: startMinute ?? this.startMinute,
      endMinute: endMinute ?? this.endMinute,
      windowStatus: windowStatus ?? this.windowStatus,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (scheduleId.present) {
      map['schedule_id'] = Variable<int>(scheduleId.value);
    }
    if (partnerId.present) {
      map['partner_id'] = Variable<int>(partnerId.value);
    }
    if (dayOfWeek.present) {
      map['day_of_week'] = Variable<int>(dayOfWeek.value);
    }
    if (startMinute.present) {
      map['start_minute'] = Variable<int>(startMinute.value);
    }
    if (endMinute.present) {
      map['end_minute'] = Variable<int>(endMinute.value);
    }
    if (windowStatus.present) {
      map['window_status'] = Variable<String>(windowStatus.value);
    }
    if (isActive.present) {
      map['is_active'] = Variable<bool>(isActive.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<String>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<String>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ProceptivitySchedulesCompanion(')
          ..write('scheduleId: $scheduleId, ')
          ..write('partnerId: $partnerId, ')
          ..write('dayOfWeek: $dayOfWeek, ')
          ..write('startMinute: $startMinute, ')
          ..write('endMinute: $endMinute, ')
          ..write('windowStatus: $windowStatus, ')
          ..write('isActive: $isActive, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

abstract class _$SafewordDatabase extends GeneratedDatabase {
  _$SafewordDatabase(QueryExecutor e) : super(e);
  $SafewordDatabaseManager get managers => $SafewordDatabaseManager(this);
  late final $UsersTable users = $UsersTable(this);
  late final $PartnerConnectionsTable partnerConnections =
      $PartnerConnectionsTable(this);
  late final $GeoLocationsTable geoLocations = $GeoLocationsTable(this);
  late final $SpeakerEmbeddingsTable speakerEmbeddings =
      $SpeakerEmbeddingsTable(this);
  late final $ConsentTypesTable consentTypes = $ConsentTypesTable(this);
  late final $ConsentDocumentsTable consentDocuments = $ConsentDocumentsTable(
    this,
  );
  late final $UserConsentsTable userConsents = $UserConsentsTable(this);
  late final $UserAchievementsTable userAchievements = $UserAchievementsTable(
    this,
  );
  late final $ConsentSessionsTable consentSessions = $ConsentSessionsTable(
    this,
  );
  late final $SafewordEventsTable safewordEvents = $SafewordEventsTable(this);
  late final $ConflictRecordingsTable conflictRecordings =
      $ConflictRecordingsTable(this);
  late final $PartnersTable partners = $PartnersTable(this);
  late final $PartnerVerificationsTable partnerVerifications =
      $PartnerVerificationsTable(this);
  late final $PartnerDevicesTable partnerDevices = $PartnerDevicesTable(this);
  late final $PartnerRelationshipsTable partnerRelationships =
      $PartnerRelationshipsTable(this);
  late final $SessionFollowupDataTableTable sessionFollowupDataTable =
      $SessionFollowupDataTableTable(this);
  late final $UserRetentionPreferencesTable userRetentionPreferences =
      $UserRetentionPreferencesTable(this);
  late final $PartnerConsentConfigsTable partnerConsentConfigs =
      $PartnerConsentConfigsTable(this);
  late final $ConsentTopicRegistriesTable consentTopicRegistries =
      $ConsentTopicRegistriesTable(this);
  late final $RelationshipMilestonesTable relationshipMilestones =
      $RelationshipMilestonesTable(this);
  late final $StdTestDocumentsTable stdTestDocuments = $StdTestDocumentsTable(
    this,
  );
  late final $StdTestReminderSettingsTable stdTestReminderSettings =
      $StdTestReminderSettingsTable(this);
  late final $ProceptivityStatesTable proceptivityStates =
      $ProceptivityStatesTable(this);
  late final $ProceptivitySchedulesTable proceptivitySchedules =
      $ProceptivitySchedulesTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    users,
    partnerConnections,
    geoLocations,
    speakerEmbeddings,
    consentTypes,
    consentDocuments,
    userConsents,
    userAchievements,
    consentSessions,
    safewordEvents,
    conflictRecordings,
    partners,
    partnerVerifications,
    partnerDevices,
    partnerRelationships,
    sessionFollowupDataTable,
    userRetentionPreferences,
    partnerConsentConfigs,
    consentTopicRegistries,
    relationshipMilestones,
    stdTestDocuments,
    stdTestReminderSettings,
    proceptivityStates,
    proceptivitySchedules,
  ];
}

typedef $$UsersTableCreateCompanionBuilder =
    UsersCompanion Function({
      required String userId,
      Value<int?> globalUserId,
      required String userState,
      required String firstName,
      required String lastName,
      required String displayName,
      required int age,
      required DateTime dateOfBirth,
      required String gender,
      Value<String?> preferredPronouns,
      Value<bool> idVerified,
      Value<String?> identification,
      required String email,
      Value<String?> phone,
      Value<int?> secretPin,
      Value<int?> decoyPin,
      Value<String?> secretCancelPhrase,
      Value<String?> alias,
      Value<String?> city,
      Value<String?> state,
      Value<String?> zip,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });
typedef $$UsersTableUpdateCompanionBuilder =
    UsersCompanion Function({
      Value<String> userId,
      Value<int?> globalUserId,
      Value<String> userState,
      Value<String> firstName,
      Value<String> lastName,
      Value<String> displayName,
      Value<int> age,
      Value<DateTime> dateOfBirth,
      Value<String> gender,
      Value<String?> preferredPronouns,
      Value<bool> idVerified,
      Value<String?> identification,
      Value<String> email,
      Value<String?> phone,
      Value<int?> secretPin,
      Value<int?> decoyPin,
      Value<String?> secretCancelPhrase,
      Value<String?> alias,
      Value<String?> city,
      Value<String?> state,
      Value<String?> zip,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

class $$UsersTableFilterComposer
    extends Composer<_$SafewordDatabase, $UsersTable> {
  $$UsersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get globalUserId => $composableBuilder(
    column: $table.globalUserId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get userState => $composableBuilder(
    column: $table.userState,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get firstName => $composableBuilder(
    column: $table.firstName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastName => $composableBuilder(
    column: $table.lastName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get age => $composableBuilder(
    column: $table.age,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get dateOfBirth => $composableBuilder(
    column: $table.dateOfBirth,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get gender => $composableBuilder(
    column: $table.gender,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get preferredPronouns => $composableBuilder(
    column: $table.preferredPronouns,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get idVerified => $composableBuilder(
    column: $table.idVerified,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get identification => $composableBuilder(
    column: $table.identification,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get email => $composableBuilder(
    column: $table.email,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get phone => $composableBuilder(
    column: $table.phone,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get secretPin => $composableBuilder(
    column: $table.secretPin,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get decoyPin => $composableBuilder(
    column: $table.decoyPin,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get secretCancelPhrase => $composableBuilder(
    column: $table.secretCancelPhrase,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get alias => $composableBuilder(
    column: $table.alias,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get city => $composableBuilder(
    column: $table.city,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get state => $composableBuilder(
    column: $table.state,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get zip => $composableBuilder(
    column: $table.zip,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$UsersTableOrderingComposer
    extends Composer<_$SafewordDatabase, $UsersTable> {
  $$UsersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get globalUserId => $composableBuilder(
    column: $table.globalUserId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get userState => $composableBuilder(
    column: $table.userState,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get firstName => $composableBuilder(
    column: $table.firstName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastName => $composableBuilder(
    column: $table.lastName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get age => $composableBuilder(
    column: $table.age,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get dateOfBirth => $composableBuilder(
    column: $table.dateOfBirth,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get gender => $composableBuilder(
    column: $table.gender,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get preferredPronouns => $composableBuilder(
    column: $table.preferredPronouns,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get idVerified => $composableBuilder(
    column: $table.idVerified,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get identification => $composableBuilder(
    column: $table.identification,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get email => $composableBuilder(
    column: $table.email,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get phone => $composableBuilder(
    column: $table.phone,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get secretPin => $composableBuilder(
    column: $table.secretPin,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get decoyPin => $composableBuilder(
    column: $table.decoyPin,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get secretCancelPhrase => $composableBuilder(
    column: $table.secretCancelPhrase,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get alias => $composableBuilder(
    column: $table.alias,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get city => $composableBuilder(
    column: $table.city,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get state => $composableBuilder(
    column: $table.state,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get zip => $composableBuilder(
    column: $table.zip,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$UsersTableAnnotationComposer
    extends Composer<_$SafewordDatabase, $UsersTable> {
  $$UsersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<int> get globalUserId => $composableBuilder(
    column: $table.globalUserId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get userState =>
      $composableBuilder(column: $table.userState, builder: (column) => column);

  GeneratedColumn<String> get firstName =>
      $composableBuilder(column: $table.firstName, builder: (column) => column);

  GeneratedColumn<String> get lastName =>
      $composableBuilder(column: $table.lastName, builder: (column) => column);

  GeneratedColumn<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => column,
  );

  GeneratedColumn<int> get age =>
      $composableBuilder(column: $table.age, builder: (column) => column);

  GeneratedColumn<DateTime> get dateOfBirth => $composableBuilder(
    column: $table.dateOfBirth,
    builder: (column) => column,
  );

  GeneratedColumn<String> get gender =>
      $composableBuilder(column: $table.gender, builder: (column) => column);

  GeneratedColumn<String> get preferredPronouns => $composableBuilder(
    column: $table.preferredPronouns,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get idVerified => $composableBuilder(
    column: $table.idVerified,
    builder: (column) => column,
  );

  GeneratedColumn<String> get identification => $composableBuilder(
    column: $table.identification,
    builder: (column) => column,
  );

  GeneratedColumn<String> get email =>
      $composableBuilder(column: $table.email, builder: (column) => column);

  GeneratedColumn<String> get phone =>
      $composableBuilder(column: $table.phone, builder: (column) => column);

  GeneratedColumn<int> get secretPin =>
      $composableBuilder(column: $table.secretPin, builder: (column) => column);

  GeneratedColumn<int> get decoyPin =>
      $composableBuilder(column: $table.decoyPin, builder: (column) => column);

  GeneratedColumn<String> get secretCancelPhrase => $composableBuilder(
    column: $table.secretCancelPhrase,
    builder: (column) => column,
  );

  GeneratedColumn<String> get alias =>
      $composableBuilder(column: $table.alias, builder: (column) => column);

  GeneratedColumn<String> get city =>
      $composableBuilder(column: $table.city, builder: (column) => column);

  GeneratedColumn<String> get state =>
      $composableBuilder(column: $table.state, builder: (column) => column);

  GeneratedColumn<String> get zip =>
      $composableBuilder(column: $table.zip, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$UsersTableTableManager
    extends
        RootTableManager<
          _$SafewordDatabase,
          $UsersTable,
          User,
          $$UsersTableFilterComposer,
          $$UsersTableOrderingComposer,
          $$UsersTableAnnotationComposer,
          $$UsersTableCreateCompanionBuilder,
          $$UsersTableUpdateCompanionBuilder,
          (User, BaseReferences<_$SafewordDatabase, $UsersTable, User>),
          User,
          PrefetchHooks Function()
        > {
  $$UsersTableTableManager(_$SafewordDatabase db, $UsersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$UsersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$UsersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$UsersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> userId = const Value.absent(),
                Value<int?> globalUserId = const Value.absent(),
                Value<String> userState = const Value.absent(),
                Value<String> firstName = const Value.absent(),
                Value<String> lastName = const Value.absent(),
                Value<String> displayName = const Value.absent(),
                Value<int> age = const Value.absent(),
                Value<DateTime> dateOfBirth = const Value.absent(),
                Value<String> gender = const Value.absent(),
                Value<String?> preferredPronouns = const Value.absent(),
                Value<bool> idVerified = const Value.absent(),
                Value<String?> identification = const Value.absent(),
                Value<String> email = const Value.absent(),
                Value<String?> phone = const Value.absent(),
                Value<int?> secretPin = const Value.absent(),
                Value<int?> decoyPin = const Value.absent(),
                Value<String?> secretCancelPhrase = const Value.absent(),
                Value<String?> alias = const Value.absent(),
                Value<String?> city = const Value.absent(),
                Value<String?> state = const Value.absent(),
                Value<String?> zip = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => UsersCompanion(
                userId: userId,
                globalUserId: globalUserId,
                userState: userState,
                firstName: firstName,
                lastName: lastName,
                displayName: displayName,
                age: age,
                dateOfBirth: dateOfBirth,
                gender: gender,
                preferredPronouns: preferredPronouns,
                idVerified: idVerified,
                identification: identification,
                email: email,
                phone: phone,
                secretPin: secretPin,
                decoyPin: decoyPin,
                secretCancelPhrase: secretCancelPhrase,
                alias: alias,
                city: city,
                state: state,
                zip: zip,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String userId,
                Value<int?> globalUserId = const Value.absent(),
                required String userState,
                required String firstName,
                required String lastName,
                required String displayName,
                required int age,
                required DateTime dateOfBirth,
                required String gender,
                Value<String?> preferredPronouns = const Value.absent(),
                Value<bool> idVerified = const Value.absent(),
                Value<String?> identification = const Value.absent(),
                required String email,
                Value<String?> phone = const Value.absent(),
                Value<int?> secretPin = const Value.absent(),
                Value<int?> decoyPin = const Value.absent(),
                Value<String?> secretCancelPhrase = const Value.absent(),
                Value<String?> alias = const Value.absent(),
                Value<String?> city = const Value.absent(),
                Value<String?> state = const Value.absent(),
                Value<String?> zip = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => UsersCompanion.insert(
                userId: userId,
                globalUserId: globalUserId,
                userState: userState,
                firstName: firstName,
                lastName: lastName,
                displayName: displayName,
                age: age,
                dateOfBirth: dateOfBirth,
                gender: gender,
                preferredPronouns: preferredPronouns,
                idVerified: idVerified,
                identification: identification,
                email: email,
                phone: phone,
                secretPin: secretPin,
                decoyPin: decoyPin,
                secretCancelPhrase: secretCancelPhrase,
                alias: alias,
                city: city,
                state: state,
                zip: zip,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$UsersTableProcessedTableManager =
    ProcessedTableManager<
      _$SafewordDatabase,
      $UsersTable,
      User,
      $$UsersTableFilterComposer,
      $$UsersTableOrderingComposer,
      $$UsersTableAnnotationComposer,
      $$UsersTableCreateCompanionBuilder,
      $$UsersTableUpdateCompanionBuilder,
      (User, BaseReferences<_$SafewordDatabase, $UsersTable, User>),
      User,
      PrefetchHooks Function()
    >;
typedef $$PartnerConnectionsTableCreateCompanionBuilder =
    PartnerConnectionsCompanion Function({
      required String connectionId,
      required String connectionState,
      required String userAId,
      required String userBId,
      Value<DateTime?> firstDate,
      Value<DateTime?> firstKiss,
      required DateTime linkDate,
      Value<DateTime?> endDate,
      Value<bool> isStable,
      Value<int?> connectionQualityAView,
      Value<int?> connectionQualityBView,
      Value<int?> connectionSafetyAView,
      Value<int?> connectionSafetyBView,
      Value<int> loveTankA,
      Value<int> loveTankB,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });
typedef $$PartnerConnectionsTableUpdateCompanionBuilder =
    PartnerConnectionsCompanion Function({
      Value<String> connectionId,
      Value<String> connectionState,
      Value<String> userAId,
      Value<String> userBId,
      Value<DateTime?> firstDate,
      Value<DateTime?> firstKiss,
      Value<DateTime> linkDate,
      Value<DateTime?> endDate,
      Value<bool> isStable,
      Value<int?> connectionQualityAView,
      Value<int?> connectionQualityBView,
      Value<int?> connectionSafetyAView,
      Value<int?> connectionSafetyBView,
      Value<int> loveTankA,
      Value<int> loveTankB,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

class $$PartnerConnectionsTableFilterComposer
    extends Composer<_$SafewordDatabase, $PartnerConnectionsTable> {
  $$PartnerConnectionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get connectionId => $composableBuilder(
    column: $table.connectionId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get connectionState => $composableBuilder(
    column: $table.connectionState,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get userAId => $composableBuilder(
    column: $table.userAId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get userBId => $composableBuilder(
    column: $table.userBId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get firstDate => $composableBuilder(
    column: $table.firstDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get firstKiss => $composableBuilder(
    column: $table.firstKiss,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get linkDate => $composableBuilder(
    column: $table.linkDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get endDate => $composableBuilder(
    column: $table.endDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isStable => $composableBuilder(
    column: $table.isStable,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get connectionQualityAView => $composableBuilder(
    column: $table.connectionQualityAView,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get connectionQualityBView => $composableBuilder(
    column: $table.connectionQualityBView,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get connectionSafetyAView => $composableBuilder(
    column: $table.connectionSafetyAView,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get connectionSafetyBView => $composableBuilder(
    column: $table.connectionSafetyBView,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get loveTankA => $composableBuilder(
    column: $table.loveTankA,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get loveTankB => $composableBuilder(
    column: $table.loveTankB,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PartnerConnectionsTableOrderingComposer
    extends Composer<_$SafewordDatabase, $PartnerConnectionsTable> {
  $$PartnerConnectionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get connectionId => $composableBuilder(
    column: $table.connectionId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get connectionState => $composableBuilder(
    column: $table.connectionState,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get userAId => $composableBuilder(
    column: $table.userAId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get userBId => $composableBuilder(
    column: $table.userBId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get firstDate => $composableBuilder(
    column: $table.firstDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get firstKiss => $composableBuilder(
    column: $table.firstKiss,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get linkDate => $composableBuilder(
    column: $table.linkDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get endDate => $composableBuilder(
    column: $table.endDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isStable => $composableBuilder(
    column: $table.isStable,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get connectionQualityAView => $composableBuilder(
    column: $table.connectionQualityAView,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get connectionQualityBView => $composableBuilder(
    column: $table.connectionQualityBView,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get connectionSafetyAView => $composableBuilder(
    column: $table.connectionSafetyAView,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get connectionSafetyBView => $composableBuilder(
    column: $table.connectionSafetyBView,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get loveTankA => $composableBuilder(
    column: $table.loveTankA,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get loveTankB => $composableBuilder(
    column: $table.loveTankB,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PartnerConnectionsTableAnnotationComposer
    extends Composer<_$SafewordDatabase, $PartnerConnectionsTable> {
  $$PartnerConnectionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get connectionId => $composableBuilder(
    column: $table.connectionId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get connectionState => $composableBuilder(
    column: $table.connectionState,
    builder: (column) => column,
  );

  GeneratedColumn<String> get userAId =>
      $composableBuilder(column: $table.userAId, builder: (column) => column);

  GeneratedColumn<String> get userBId =>
      $composableBuilder(column: $table.userBId, builder: (column) => column);

  GeneratedColumn<DateTime> get firstDate =>
      $composableBuilder(column: $table.firstDate, builder: (column) => column);

  GeneratedColumn<DateTime> get firstKiss =>
      $composableBuilder(column: $table.firstKiss, builder: (column) => column);

  GeneratedColumn<DateTime> get linkDate =>
      $composableBuilder(column: $table.linkDate, builder: (column) => column);

  GeneratedColumn<DateTime> get endDate =>
      $composableBuilder(column: $table.endDate, builder: (column) => column);

  GeneratedColumn<bool> get isStable =>
      $composableBuilder(column: $table.isStable, builder: (column) => column);

  GeneratedColumn<int> get connectionQualityAView => $composableBuilder(
    column: $table.connectionQualityAView,
    builder: (column) => column,
  );

  GeneratedColumn<int> get connectionQualityBView => $composableBuilder(
    column: $table.connectionQualityBView,
    builder: (column) => column,
  );

  GeneratedColumn<int> get connectionSafetyAView => $composableBuilder(
    column: $table.connectionSafetyAView,
    builder: (column) => column,
  );

  GeneratedColumn<int> get connectionSafetyBView => $composableBuilder(
    column: $table.connectionSafetyBView,
    builder: (column) => column,
  );

  GeneratedColumn<int> get loveTankA =>
      $composableBuilder(column: $table.loveTankA, builder: (column) => column);

  GeneratedColumn<int> get loveTankB =>
      $composableBuilder(column: $table.loveTankB, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$PartnerConnectionsTableTableManager
    extends
        RootTableManager<
          _$SafewordDatabase,
          $PartnerConnectionsTable,
          PartnerConnection,
          $$PartnerConnectionsTableFilterComposer,
          $$PartnerConnectionsTableOrderingComposer,
          $$PartnerConnectionsTableAnnotationComposer,
          $$PartnerConnectionsTableCreateCompanionBuilder,
          $$PartnerConnectionsTableUpdateCompanionBuilder,
          (
            PartnerConnection,
            BaseReferences<
              _$SafewordDatabase,
              $PartnerConnectionsTable,
              PartnerConnection
            >,
          ),
          PartnerConnection,
          PrefetchHooks Function()
        > {
  $$PartnerConnectionsTableTableManager(
    _$SafewordDatabase db,
    $PartnerConnectionsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PartnerConnectionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PartnerConnectionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PartnerConnectionsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> connectionId = const Value.absent(),
                Value<String> connectionState = const Value.absent(),
                Value<String> userAId = const Value.absent(),
                Value<String> userBId = const Value.absent(),
                Value<DateTime?> firstDate = const Value.absent(),
                Value<DateTime?> firstKiss = const Value.absent(),
                Value<DateTime> linkDate = const Value.absent(),
                Value<DateTime?> endDate = const Value.absent(),
                Value<bool> isStable = const Value.absent(),
                Value<int?> connectionQualityAView = const Value.absent(),
                Value<int?> connectionQualityBView = const Value.absent(),
                Value<int?> connectionSafetyAView = const Value.absent(),
                Value<int?> connectionSafetyBView = const Value.absent(),
                Value<int> loveTankA = const Value.absent(),
                Value<int> loveTankB = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PartnerConnectionsCompanion(
                connectionId: connectionId,
                connectionState: connectionState,
                userAId: userAId,
                userBId: userBId,
                firstDate: firstDate,
                firstKiss: firstKiss,
                linkDate: linkDate,
                endDate: endDate,
                isStable: isStable,
                connectionQualityAView: connectionQualityAView,
                connectionQualityBView: connectionQualityBView,
                connectionSafetyAView: connectionSafetyAView,
                connectionSafetyBView: connectionSafetyBView,
                loveTankA: loveTankA,
                loveTankB: loveTankB,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String connectionId,
                required String connectionState,
                required String userAId,
                required String userBId,
                Value<DateTime?> firstDate = const Value.absent(),
                Value<DateTime?> firstKiss = const Value.absent(),
                required DateTime linkDate,
                Value<DateTime?> endDate = const Value.absent(),
                Value<bool> isStable = const Value.absent(),
                Value<int?> connectionQualityAView = const Value.absent(),
                Value<int?> connectionQualityBView = const Value.absent(),
                Value<int?> connectionSafetyAView = const Value.absent(),
                Value<int?> connectionSafetyBView = const Value.absent(),
                Value<int> loveTankA = const Value.absent(),
                Value<int> loveTankB = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PartnerConnectionsCompanion.insert(
                connectionId: connectionId,
                connectionState: connectionState,
                userAId: userAId,
                userBId: userBId,
                firstDate: firstDate,
                firstKiss: firstKiss,
                linkDate: linkDate,
                endDate: endDate,
                isStable: isStable,
                connectionQualityAView: connectionQualityAView,
                connectionQualityBView: connectionQualityBView,
                connectionSafetyAView: connectionSafetyAView,
                connectionSafetyBView: connectionSafetyBView,
                loveTankA: loveTankA,
                loveTankB: loveTankB,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PartnerConnectionsTableProcessedTableManager =
    ProcessedTableManager<
      _$SafewordDatabase,
      $PartnerConnectionsTable,
      PartnerConnection,
      $$PartnerConnectionsTableFilterComposer,
      $$PartnerConnectionsTableOrderingComposer,
      $$PartnerConnectionsTableAnnotationComposer,
      $$PartnerConnectionsTableCreateCompanionBuilder,
      $$PartnerConnectionsTableUpdateCompanionBuilder,
      (
        PartnerConnection,
        BaseReferences<
          _$SafewordDatabase,
          $PartnerConnectionsTable,
          PartnerConnection
        >,
      ),
      PartnerConnection,
      PrefetchHooks Function()
    >;
typedef $$GeoLocationsTableCreateCompanionBuilder =
    GeoLocationsCompanion Function({
      Value<int> locationId,
      required double latitude,
      required double longitude,
      Value<double?> accuracyMeters,
      required String associatedUserId,
      Value<bool> isBedroom,
      Value<String?> name,
      Value<String?> streetNumber,
      Value<String?> streetName,
      Value<String?> city,
      Value<String?> state,
      Value<String?> postalCode,
      Value<String?> country,
      Value<String?> formattedAddress,
      Value<String?> placeId,
      Value<String?> floorLevel,
      Value<String?> roomDetails,
      Value<String?> accessCode,
      Value<String?> locationNotes,
      Value<DateTime> createdAt,
    });
typedef $$GeoLocationsTableUpdateCompanionBuilder =
    GeoLocationsCompanion Function({
      Value<int> locationId,
      Value<double> latitude,
      Value<double> longitude,
      Value<double?> accuracyMeters,
      Value<String> associatedUserId,
      Value<bool> isBedroom,
      Value<String?> name,
      Value<String?> streetNumber,
      Value<String?> streetName,
      Value<String?> city,
      Value<String?> state,
      Value<String?> postalCode,
      Value<String?> country,
      Value<String?> formattedAddress,
      Value<String?> placeId,
      Value<String?> floorLevel,
      Value<String?> roomDetails,
      Value<String?> accessCode,
      Value<String?> locationNotes,
      Value<DateTime> createdAt,
    });

class $$GeoLocationsTableFilterComposer
    extends Composer<_$SafewordDatabase, $GeoLocationsTable> {
  $$GeoLocationsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get locationId => $composableBuilder(
    column: $table.locationId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get latitude => $composableBuilder(
    column: $table.latitude,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get longitude => $composableBuilder(
    column: $table.longitude,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get accuracyMeters => $composableBuilder(
    column: $table.accuracyMeters,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get associatedUserId => $composableBuilder(
    column: $table.associatedUserId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isBedroom => $composableBuilder(
    column: $table.isBedroom,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get streetNumber => $composableBuilder(
    column: $table.streetNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get streetName => $composableBuilder(
    column: $table.streetName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get city => $composableBuilder(
    column: $table.city,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get state => $composableBuilder(
    column: $table.state,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get postalCode => $composableBuilder(
    column: $table.postalCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get country => $composableBuilder(
    column: $table.country,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get formattedAddress => $composableBuilder(
    column: $table.formattedAddress,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get placeId => $composableBuilder(
    column: $table.placeId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get floorLevel => $composableBuilder(
    column: $table.floorLevel,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get roomDetails => $composableBuilder(
    column: $table.roomDetails,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get accessCode => $composableBuilder(
    column: $table.accessCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get locationNotes => $composableBuilder(
    column: $table.locationNotes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$GeoLocationsTableOrderingComposer
    extends Composer<_$SafewordDatabase, $GeoLocationsTable> {
  $$GeoLocationsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get locationId => $composableBuilder(
    column: $table.locationId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get latitude => $composableBuilder(
    column: $table.latitude,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get longitude => $composableBuilder(
    column: $table.longitude,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get accuracyMeters => $composableBuilder(
    column: $table.accuracyMeters,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get associatedUserId => $composableBuilder(
    column: $table.associatedUserId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isBedroom => $composableBuilder(
    column: $table.isBedroom,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get streetNumber => $composableBuilder(
    column: $table.streetNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get streetName => $composableBuilder(
    column: $table.streetName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get city => $composableBuilder(
    column: $table.city,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get state => $composableBuilder(
    column: $table.state,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get postalCode => $composableBuilder(
    column: $table.postalCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get country => $composableBuilder(
    column: $table.country,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get formattedAddress => $composableBuilder(
    column: $table.formattedAddress,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get placeId => $composableBuilder(
    column: $table.placeId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get floorLevel => $composableBuilder(
    column: $table.floorLevel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get roomDetails => $composableBuilder(
    column: $table.roomDetails,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get accessCode => $composableBuilder(
    column: $table.accessCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get locationNotes => $composableBuilder(
    column: $table.locationNotes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$GeoLocationsTableAnnotationComposer
    extends Composer<_$SafewordDatabase, $GeoLocationsTable> {
  $$GeoLocationsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get locationId => $composableBuilder(
    column: $table.locationId,
    builder: (column) => column,
  );

  GeneratedColumn<double> get latitude =>
      $composableBuilder(column: $table.latitude, builder: (column) => column);

  GeneratedColumn<double> get longitude =>
      $composableBuilder(column: $table.longitude, builder: (column) => column);

  GeneratedColumn<double> get accuracyMeters => $composableBuilder(
    column: $table.accuracyMeters,
    builder: (column) => column,
  );

  GeneratedColumn<String> get associatedUserId => $composableBuilder(
    column: $table.associatedUserId,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isBedroom =>
      $composableBuilder(column: $table.isBedroom, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get streetNumber => $composableBuilder(
    column: $table.streetNumber,
    builder: (column) => column,
  );

  GeneratedColumn<String> get streetName => $composableBuilder(
    column: $table.streetName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get city =>
      $composableBuilder(column: $table.city, builder: (column) => column);

  GeneratedColumn<String> get state =>
      $composableBuilder(column: $table.state, builder: (column) => column);

  GeneratedColumn<String> get postalCode => $composableBuilder(
    column: $table.postalCode,
    builder: (column) => column,
  );

  GeneratedColumn<String> get country =>
      $composableBuilder(column: $table.country, builder: (column) => column);

  GeneratedColumn<String> get formattedAddress => $composableBuilder(
    column: $table.formattedAddress,
    builder: (column) => column,
  );

  GeneratedColumn<String> get placeId =>
      $composableBuilder(column: $table.placeId, builder: (column) => column);

  GeneratedColumn<String> get floorLevel => $composableBuilder(
    column: $table.floorLevel,
    builder: (column) => column,
  );

  GeneratedColumn<String> get roomDetails => $composableBuilder(
    column: $table.roomDetails,
    builder: (column) => column,
  );

  GeneratedColumn<String> get accessCode => $composableBuilder(
    column: $table.accessCode,
    builder: (column) => column,
  );

  GeneratedColumn<String> get locationNotes => $composableBuilder(
    column: $table.locationNotes,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$GeoLocationsTableTableManager
    extends
        RootTableManager<
          _$SafewordDatabase,
          $GeoLocationsTable,
          GeoLocation,
          $$GeoLocationsTableFilterComposer,
          $$GeoLocationsTableOrderingComposer,
          $$GeoLocationsTableAnnotationComposer,
          $$GeoLocationsTableCreateCompanionBuilder,
          $$GeoLocationsTableUpdateCompanionBuilder,
          (
            GeoLocation,
            BaseReferences<_$SafewordDatabase, $GeoLocationsTable, GeoLocation>,
          ),
          GeoLocation,
          PrefetchHooks Function()
        > {
  $$GeoLocationsTableTableManager(
    _$SafewordDatabase db,
    $GeoLocationsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$GeoLocationsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$GeoLocationsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$GeoLocationsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> locationId = const Value.absent(),
                Value<double> latitude = const Value.absent(),
                Value<double> longitude = const Value.absent(),
                Value<double?> accuracyMeters = const Value.absent(),
                Value<String> associatedUserId = const Value.absent(),
                Value<bool> isBedroom = const Value.absent(),
                Value<String?> name = const Value.absent(),
                Value<String?> streetNumber = const Value.absent(),
                Value<String?> streetName = const Value.absent(),
                Value<String?> city = const Value.absent(),
                Value<String?> state = const Value.absent(),
                Value<String?> postalCode = const Value.absent(),
                Value<String?> country = const Value.absent(),
                Value<String?> formattedAddress = const Value.absent(),
                Value<String?> placeId = const Value.absent(),
                Value<String?> floorLevel = const Value.absent(),
                Value<String?> roomDetails = const Value.absent(),
                Value<String?> accessCode = const Value.absent(),
                Value<String?> locationNotes = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => GeoLocationsCompanion(
                locationId: locationId,
                latitude: latitude,
                longitude: longitude,
                accuracyMeters: accuracyMeters,
                associatedUserId: associatedUserId,
                isBedroom: isBedroom,
                name: name,
                streetNumber: streetNumber,
                streetName: streetName,
                city: city,
                state: state,
                postalCode: postalCode,
                country: country,
                formattedAddress: formattedAddress,
                placeId: placeId,
                floorLevel: floorLevel,
                roomDetails: roomDetails,
                accessCode: accessCode,
                locationNotes: locationNotes,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> locationId = const Value.absent(),
                required double latitude,
                required double longitude,
                Value<double?> accuracyMeters = const Value.absent(),
                required String associatedUserId,
                Value<bool> isBedroom = const Value.absent(),
                Value<String?> name = const Value.absent(),
                Value<String?> streetNumber = const Value.absent(),
                Value<String?> streetName = const Value.absent(),
                Value<String?> city = const Value.absent(),
                Value<String?> state = const Value.absent(),
                Value<String?> postalCode = const Value.absent(),
                Value<String?> country = const Value.absent(),
                Value<String?> formattedAddress = const Value.absent(),
                Value<String?> placeId = const Value.absent(),
                Value<String?> floorLevel = const Value.absent(),
                Value<String?> roomDetails = const Value.absent(),
                Value<String?> accessCode = const Value.absent(),
                Value<String?> locationNotes = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => GeoLocationsCompanion.insert(
                locationId: locationId,
                latitude: latitude,
                longitude: longitude,
                accuracyMeters: accuracyMeters,
                associatedUserId: associatedUserId,
                isBedroom: isBedroom,
                name: name,
                streetNumber: streetNumber,
                streetName: streetName,
                city: city,
                state: state,
                postalCode: postalCode,
                country: country,
                formattedAddress: formattedAddress,
                placeId: placeId,
                floorLevel: floorLevel,
                roomDetails: roomDetails,
                accessCode: accessCode,
                locationNotes: locationNotes,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$GeoLocationsTableProcessedTableManager =
    ProcessedTableManager<
      _$SafewordDatabase,
      $GeoLocationsTable,
      GeoLocation,
      $$GeoLocationsTableFilterComposer,
      $$GeoLocationsTableOrderingComposer,
      $$GeoLocationsTableAnnotationComposer,
      $$GeoLocationsTableCreateCompanionBuilder,
      $$GeoLocationsTableUpdateCompanionBuilder,
      (
        GeoLocation,
        BaseReferences<_$SafewordDatabase, $GeoLocationsTable, GeoLocation>,
      ),
      GeoLocation,
      PrefetchHooks Function()
    >;
typedef $$SpeakerEmbeddingsTableCreateCompanionBuilder =
    SpeakerEmbeddingsCompanion Function({
      Value<int> id,
      required String speakerName,
      required Uint8List embedding,
      Value<DateTime> createdAt,
    });
typedef $$SpeakerEmbeddingsTableUpdateCompanionBuilder =
    SpeakerEmbeddingsCompanion Function({
      Value<int> id,
      Value<String> speakerName,
      Value<Uint8List> embedding,
      Value<DateTime> createdAt,
    });

class $$SpeakerEmbeddingsTableFilterComposer
    extends Composer<_$SafewordDatabase, $SpeakerEmbeddingsTable> {
  $$SpeakerEmbeddingsTableFilterComposer({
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

  ColumnFilters<String> get speakerName => $composableBuilder(
    column: $table.speakerName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<Uint8List> get embedding => $composableBuilder(
    column: $table.embedding,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SpeakerEmbeddingsTableOrderingComposer
    extends Composer<_$SafewordDatabase, $SpeakerEmbeddingsTable> {
  $$SpeakerEmbeddingsTableOrderingComposer({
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

  ColumnOrderings<String> get speakerName => $composableBuilder(
    column: $table.speakerName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<Uint8List> get embedding => $composableBuilder(
    column: $table.embedding,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SpeakerEmbeddingsTableAnnotationComposer
    extends Composer<_$SafewordDatabase, $SpeakerEmbeddingsTable> {
  $$SpeakerEmbeddingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get speakerName => $composableBuilder(
    column: $table.speakerName,
    builder: (column) => column,
  );

  GeneratedColumn<Uint8List> get embedding =>
      $composableBuilder(column: $table.embedding, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$SpeakerEmbeddingsTableTableManager
    extends
        RootTableManager<
          _$SafewordDatabase,
          $SpeakerEmbeddingsTable,
          SpeakerEmbedding,
          $$SpeakerEmbeddingsTableFilterComposer,
          $$SpeakerEmbeddingsTableOrderingComposer,
          $$SpeakerEmbeddingsTableAnnotationComposer,
          $$SpeakerEmbeddingsTableCreateCompanionBuilder,
          $$SpeakerEmbeddingsTableUpdateCompanionBuilder,
          (
            SpeakerEmbedding,
            BaseReferences<
              _$SafewordDatabase,
              $SpeakerEmbeddingsTable,
              SpeakerEmbedding
            >,
          ),
          SpeakerEmbedding,
          PrefetchHooks Function()
        > {
  $$SpeakerEmbeddingsTableTableManager(
    _$SafewordDatabase db,
    $SpeakerEmbeddingsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SpeakerEmbeddingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SpeakerEmbeddingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SpeakerEmbeddingsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> speakerName = const Value.absent(),
                Value<Uint8List> embedding = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => SpeakerEmbeddingsCompanion(
                id: id,
                speakerName: speakerName,
                embedding: embedding,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String speakerName,
                required Uint8List embedding,
                Value<DateTime> createdAt = const Value.absent(),
              }) => SpeakerEmbeddingsCompanion.insert(
                id: id,
                speakerName: speakerName,
                embedding: embedding,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SpeakerEmbeddingsTableProcessedTableManager =
    ProcessedTableManager<
      _$SafewordDatabase,
      $SpeakerEmbeddingsTable,
      SpeakerEmbedding,
      $$SpeakerEmbeddingsTableFilterComposer,
      $$SpeakerEmbeddingsTableOrderingComposer,
      $$SpeakerEmbeddingsTableAnnotationComposer,
      $$SpeakerEmbeddingsTableCreateCompanionBuilder,
      $$SpeakerEmbeddingsTableUpdateCompanionBuilder,
      (
        SpeakerEmbedding,
        BaseReferences<
          _$SafewordDatabase,
          $SpeakerEmbeddingsTable,
          SpeakerEmbedding
        >,
      ),
      SpeakerEmbedding,
      PrefetchHooks Function()
    >;
typedef $$ConsentTypesTableCreateCompanionBuilder =
    ConsentTypesCompanion Function({
      required String consentTypeId,
      required String name,
      Value<String?> description,
      Value<bool> isMandatory,
      required String category,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });
typedef $$ConsentTypesTableUpdateCompanionBuilder =
    ConsentTypesCompanion Function({
      Value<String> consentTypeId,
      Value<String> name,
      Value<String?> description,
      Value<bool> isMandatory,
      Value<String> category,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

class $$ConsentTypesTableFilterComposer
    extends Composer<_$SafewordDatabase, $ConsentTypesTable> {
  $$ConsentTypesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get consentTypeId => $composableBuilder(
    column: $table.consentTypeId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isMandatory => $composableBuilder(
    column: $table.isMandatory,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ConsentTypesTableOrderingComposer
    extends Composer<_$SafewordDatabase, $ConsentTypesTable> {
  $$ConsentTypesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get consentTypeId => $composableBuilder(
    column: $table.consentTypeId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isMandatory => $composableBuilder(
    column: $table.isMandatory,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ConsentTypesTableAnnotationComposer
    extends Composer<_$SafewordDatabase, $ConsentTypesTable> {
  $$ConsentTypesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get consentTypeId => $composableBuilder(
    column: $table.consentTypeId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isMandatory => $composableBuilder(
    column: $table.isMandatory,
    builder: (column) => column,
  );

  GeneratedColumn<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$ConsentTypesTableTableManager
    extends
        RootTableManager<
          _$SafewordDatabase,
          $ConsentTypesTable,
          ConsentType,
          $$ConsentTypesTableFilterComposer,
          $$ConsentTypesTableOrderingComposer,
          $$ConsentTypesTableAnnotationComposer,
          $$ConsentTypesTableCreateCompanionBuilder,
          $$ConsentTypesTableUpdateCompanionBuilder,
          (
            ConsentType,
            BaseReferences<_$SafewordDatabase, $ConsentTypesTable, ConsentType>,
          ),
          ConsentType,
          PrefetchHooks Function()
        > {
  $$ConsentTypesTableTableManager(
    _$SafewordDatabase db,
    $ConsentTypesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ConsentTypesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ConsentTypesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ConsentTypesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> consentTypeId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String?> description = const Value.absent(),
                Value<bool> isMandatory = const Value.absent(),
                Value<String> category = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ConsentTypesCompanion(
                consentTypeId: consentTypeId,
                name: name,
                description: description,
                isMandatory: isMandatory,
                category: category,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String consentTypeId,
                required String name,
                Value<String?> description = const Value.absent(),
                Value<bool> isMandatory = const Value.absent(),
                required String category,
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ConsentTypesCompanion.insert(
                consentTypeId: consentTypeId,
                name: name,
                description: description,
                isMandatory: isMandatory,
                category: category,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ConsentTypesTableProcessedTableManager =
    ProcessedTableManager<
      _$SafewordDatabase,
      $ConsentTypesTable,
      ConsentType,
      $$ConsentTypesTableFilterComposer,
      $$ConsentTypesTableOrderingComposer,
      $$ConsentTypesTableAnnotationComposer,
      $$ConsentTypesTableCreateCompanionBuilder,
      $$ConsentTypesTableUpdateCompanionBuilder,
      (
        ConsentType,
        BaseReferences<_$SafewordDatabase, $ConsentTypesTable, ConsentType>,
      ),
      ConsentType,
      PrefetchHooks Function()
    >;
typedef $$ConsentDocumentsTableCreateCompanionBuilder =
    ConsentDocumentsCompanion Function({
      required String documentId,
      required String consentTypeId,
      required String version,
      required String title,
      required String content,
      Value<String?> summary,
      required DateTime effectiveDate,
      Value<DateTime> createdAt,
      Value<bool> isActive,
      Value<bool> requiresReConsent,
      Value<int> rowid,
    });
typedef $$ConsentDocumentsTableUpdateCompanionBuilder =
    ConsentDocumentsCompanion Function({
      Value<String> documentId,
      Value<String> consentTypeId,
      Value<String> version,
      Value<String> title,
      Value<String> content,
      Value<String?> summary,
      Value<DateTime> effectiveDate,
      Value<DateTime> createdAt,
      Value<bool> isActive,
      Value<bool> requiresReConsent,
      Value<int> rowid,
    });

class $$ConsentDocumentsTableFilterComposer
    extends Composer<_$SafewordDatabase, $ConsentDocumentsTable> {
  $$ConsentDocumentsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get documentId => $composableBuilder(
    column: $table.documentId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get consentTypeId => $composableBuilder(
    column: $table.consentTypeId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get content => $composableBuilder(
    column: $table.content,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get summary => $composableBuilder(
    column: $table.summary,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get effectiveDate => $composableBuilder(
    column: $table.effectiveDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isActive => $composableBuilder(
    column: $table.isActive,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get requiresReConsent => $composableBuilder(
    column: $table.requiresReConsent,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ConsentDocumentsTableOrderingComposer
    extends Composer<_$SafewordDatabase, $ConsentDocumentsTable> {
  $$ConsentDocumentsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get documentId => $composableBuilder(
    column: $table.documentId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get consentTypeId => $composableBuilder(
    column: $table.consentTypeId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get content => $composableBuilder(
    column: $table.content,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get summary => $composableBuilder(
    column: $table.summary,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get effectiveDate => $composableBuilder(
    column: $table.effectiveDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isActive => $composableBuilder(
    column: $table.isActive,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get requiresReConsent => $composableBuilder(
    column: $table.requiresReConsent,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ConsentDocumentsTableAnnotationComposer
    extends Composer<_$SafewordDatabase, $ConsentDocumentsTable> {
  $$ConsentDocumentsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get documentId => $composableBuilder(
    column: $table.documentId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get consentTypeId => $composableBuilder(
    column: $table.consentTypeId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get content =>
      $composableBuilder(column: $table.content, builder: (column) => column);

  GeneratedColumn<String> get summary =>
      $composableBuilder(column: $table.summary, builder: (column) => column);

  GeneratedColumn<DateTime> get effectiveDate => $composableBuilder(
    column: $table.effectiveDate,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<bool> get isActive =>
      $composableBuilder(column: $table.isActive, builder: (column) => column);

  GeneratedColumn<bool> get requiresReConsent => $composableBuilder(
    column: $table.requiresReConsent,
    builder: (column) => column,
  );
}

class $$ConsentDocumentsTableTableManager
    extends
        RootTableManager<
          _$SafewordDatabase,
          $ConsentDocumentsTable,
          ConsentDocument,
          $$ConsentDocumentsTableFilterComposer,
          $$ConsentDocumentsTableOrderingComposer,
          $$ConsentDocumentsTableAnnotationComposer,
          $$ConsentDocumentsTableCreateCompanionBuilder,
          $$ConsentDocumentsTableUpdateCompanionBuilder,
          (
            ConsentDocument,
            BaseReferences<
              _$SafewordDatabase,
              $ConsentDocumentsTable,
              ConsentDocument
            >,
          ),
          ConsentDocument,
          PrefetchHooks Function()
        > {
  $$ConsentDocumentsTableTableManager(
    _$SafewordDatabase db,
    $ConsentDocumentsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ConsentDocumentsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ConsentDocumentsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ConsentDocumentsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> documentId = const Value.absent(),
                Value<String> consentTypeId = const Value.absent(),
                Value<String> version = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> content = const Value.absent(),
                Value<String?> summary = const Value.absent(),
                Value<DateTime> effectiveDate = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<bool> isActive = const Value.absent(),
                Value<bool> requiresReConsent = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ConsentDocumentsCompanion(
                documentId: documentId,
                consentTypeId: consentTypeId,
                version: version,
                title: title,
                content: content,
                summary: summary,
                effectiveDate: effectiveDate,
                createdAt: createdAt,
                isActive: isActive,
                requiresReConsent: requiresReConsent,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String documentId,
                required String consentTypeId,
                required String version,
                required String title,
                required String content,
                Value<String?> summary = const Value.absent(),
                required DateTime effectiveDate,
                Value<DateTime> createdAt = const Value.absent(),
                Value<bool> isActive = const Value.absent(),
                Value<bool> requiresReConsent = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ConsentDocumentsCompanion.insert(
                documentId: documentId,
                consentTypeId: consentTypeId,
                version: version,
                title: title,
                content: content,
                summary: summary,
                effectiveDate: effectiveDate,
                createdAt: createdAt,
                isActive: isActive,
                requiresReConsent: requiresReConsent,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ConsentDocumentsTableProcessedTableManager =
    ProcessedTableManager<
      _$SafewordDatabase,
      $ConsentDocumentsTable,
      ConsentDocument,
      $$ConsentDocumentsTableFilterComposer,
      $$ConsentDocumentsTableOrderingComposer,
      $$ConsentDocumentsTableAnnotationComposer,
      $$ConsentDocumentsTableCreateCompanionBuilder,
      $$ConsentDocumentsTableUpdateCompanionBuilder,
      (
        ConsentDocument,
        BaseReferences<
          _$SafewordDatabase,
          $ConsentDocumentsTable,
          ConsentDocument
        >,
      ),
      ConsentDocument,
      PrefetchHooks Function()
    >;
typedef $$UserConsentsTableCreateCompanionBuilder =
    UserConsentsCompanion Function({
      required String consentId,
      required String userId,
      required String documentId,
      required String action,
      required DateTime timestamp,
      Value<String?> ipAddress,
      Value<String?> deviceId,
      Value<String?> deviceInfo,
      Value<double?> locationLat,
      Value<double?> locationLon,
      required String method,
      Value<String?> serverConsentId,
      Value<String> syncStatus,
      Value<int> syncAttempts,
      Value<DateTime?> lastSyncAttempt,
      Value<String?> syncError,
      Value<DateTime> createdAtLocal,
      Value<int> rowid,
    });
typedef $$UserConsentsTableUpdateCompanionBuilder =
    UserConsentsCompanion Function({
      Value<String> consentId,
      Value<String> userId,
      Value<String> documentId,
      Value<String> action,
      Value<DateTime> timestamp,
      Value<String?> ipAddress,
      Value<String?> deviceId,
      Value<String?> deviceInfo,
      Value<double?> locationLat,
      Value<double?> locationLon,
      Value<String> method,
      Value<String?> serverConsentId,
      Value<String> syncStatus,
      Value<int> syncAttempts,
      Value<DateTime?> lastSyncAttempt,
      Value<String?> syncError,
      Value<DateTime> createdAtLocal,
      Value<int> rowid,
    });

class $$UserConsentsTableFilterComposer
    extends Composer<_$SafewordDatabase, $UserConsentsTable> {
  $$UserConsentsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get consentId => $composableBuilder(
    column: $table.consentId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get documentId => $composableBuilder(
    column: $table.documentId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get action => $composableBuilder(
    column: $table.action,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get timestamp => $composableBuilder(
    column: $table.timestamp,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ipAddress => $composableBuilder(
    column: $table.ipAddress,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get deviceId => $composableBuilder(
    column: $table.deviceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get deviceInfo => $composableBuilder(
    column: $table.deviceInfo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get locationLat => $composableBuilder(
    column: $table.locationLat,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get locationLon => $composableBuilder(
    column: $table.locationLon,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get method => $composableBuilder(
    column: $table.method,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get serverConsentId => $composableBuilder(
    column: $table.serverConsentId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get syncAttempts => $composableBuilder(
    column: $table.syncAttempts,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastSyncAttempt => $composableBuilder(
    column: $table.lastSyncAttempt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get syncError => $composableBuilder(
    column: $table.syncError,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAtLocal => $composableBuilder(
    column: $table.createdAtLocal,
    builder: (column) => ColumnFilters(column),
  );
}

class $$UserConsentsTableOrderingComposer
    extends Composer<_$SafewordDatabase, $UserConsentsTable> {
  $$UserConsentsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get consentId => $composableBuilder(
    column: $table.consentId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get documentId => $composableBuilder(
    column: $table.documentId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get action => $composableBuilder(
    column: $table.action,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get timestamp => $composableBuilder(
    column: $table.timestamp,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ipAddress => $composableBuilder(
    column: $table.ipAddress,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get deviceId => $composableBuilder(
    column: $table.deviceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get deviceInfo => $composableBuilder(
    column: $table.deviceInfo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get locationLat => $composableBuilder(
    column: $table.locationLat,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get locationLon => $composableBuilder(
    column: $table.locationLon,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get method => $composableBuilder(
    column: $table.method,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get serverConsentId => $composableBuilder(
    column: $table.serverConsentId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get syncAttempts => $composableBuilder(
    column: $table.syncAttempts,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastSyncAttempt => $composableBuilder(
    column: $table.lastSyncAttempt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get syncError => $composableBuilder(
    column: $table.syncError,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAtLocal => $composableBuilder(
    column: $table.createdAtLocal,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$UserConsentsTableAnnotationComposer
    extends Composer<_$SafewordDatabase, $UserConsentsTable> {
  $$UserConsentsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get consentId =>
      $composableBuilder(column: $table.consentId, builder: (column) => column);

  GeneratedColumn<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<String> get documentId => $composableBuilder(
    column: $table.documentId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get action =>
      $composableBuilder(column: $table.action, builder: (column) => column);

  GeneratedColumn<DateTime> get timestamp =>
      $composableBuilder(column: $table.timestamp, builder: (column) => column);

  GeneratedColumn<String> get ipAddress =>
      $composableBuilder(column: $table.ipAddress, builder: (column) => column);

  GeneratedColumn<String> get deviceId =>
      $composableBuilder(column: $table.deviceId, builder: (column) => column);

  GeneratedColumn<String> get deviceInfo => $composableBuilder(
    column: $table.deviceInfo,
    builder: (column) => column,
  );

  GeneratedColumn<double> get locationLat => $composableBuilder(
    column: $table.locationLat,
    builder: (column) => column,
  );

  GeneratedColumn<double> get locationLon => $composableBuilder(
    column: $table.locationLon,
    builder: (column) => column,
  );

  GeneratedColumn<String> get method =>
      $composableBuilder(column: $table.method, builder: (column) => column);

  GeneratedColumn<String> get serverConsentId => $composableBuilder(
    column: $table.serverConsentId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => column,
  );

  GeneratedColumn<int> get syncAttempts => $composableBuilder(
    column: $table.syncAttempts,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get lastSyncAttempt => $composableBuilder(
    column: $table.lastSyncAttempt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get syncError =>
      $composableBuilder(column: $table.syncError, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAtLocal => $composableBuilder(
    column: $table.createdAtLocal,
    builder: (column) => column,
  );
}

class $$UserConsentsTableTableManager
    extends
        RootTableManager<
          _$SafewordDatabase,
          $UserConsentsTable,
          UserConsent,
          $$UserConsentsTableFilterComposer,
          $$UserConsentsTableOrderingComposer,
          $$UserConsentsTableAnnotationComposer,
          $$UserConsentsTableCreateCompanionBuilder,
          $$UserConsentsTableUpdateCompanionBuilder,
          (
            UserConsent,
            BaseReferences<_$SafewordDatabase, $UserConsentsTable, UserConsent>,
          ),
          UserConsent,
          PrefetchHooks Function()
        > {
  $$UserConsentsTableTableManager(
    _$SafewordDatabase db,
    $UserConsentsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$UserConsentsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$UserConsentsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$UserConsentsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> consentId = const Value.absent(),
                Value<String> userId = const Value.absent(),
                Value<String> documentId = const Value.absent(),
                Value<String> action = const Value.absent(),
                Value<DateTime> timestamp = const Value.absent(),
                Value<String?> ipAddress = const Value.absent(),
                Value<String?> deviceId = const Value.absent(),
                Value<String?> deviceInfo = const Value.absent(),
                Value<double?> locationLat = const Value.absent(),
                Value<double?> locationLon = const Value.absent(),
                Value<String> method = const Value.absent(),
                Value<String?> serverConsentId = const Value.absent(),
                Value<String> syncStatus = const Value.absent(),
                Value<int> syncAttempts = const Value.absent(),
                Value<DateTime?> lastSyncAttempt = const Value.absent(),
                Value<String?> syncError = const Value.absent(),
                Value<DateTime> createdAtLocal = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => UserConsentsCompanion(
                consentId: consentId,
                userId: userId,
                documentId: documentId,
                action: action,
                timestamp: timestamp,
                ipAddress: ipAddress,
                deviceId: deviceId,
                deviceInfo: deviceInfo,
                locationLat: locationLat,
                locationLon: locationLon,
                method: method,
                serverConsentId: serverConsentId,
                syncStatus: syncStatus,
                syncAttempts: syncAttempts,
                lastSyncAttempt: lastSyncAttempt,
                syncError: syncError,
                createdAtLocal: createdAtLocal,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String consentId,
                required String userId,
                required String documentId,
                required String action,
                required DateTime timestamp,
                Value<String?> ipAddress = const Value.absent(),
                Value<String?> deviceId = const Value.absent(),
                Value<String?> deviceInfo = const Value.absent(),
                Value<double?> locationLat = const Value.absent(),
                Value<double?> locationLon = const Value.absent(),
                required String method,
                Value<String?> serverConsentId = const Value.absent(),
                Value<String> syncStatus = const Value.absent(),
                Value<int> syncAttempts = const Value.absent(),
                Value<DateTime?> lastSyncAttempt = const Value.absent(),
                Value<String?> syncError = const Value.absent(),
                Value<DateTime> createdAtLocal = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => UserConsentsCompanion.insert(
                consentId: consentId,
                userId: userId,
                documentId: documentId,
                action: action,
                timestamp: timestamp,
                ipAddress: ipAddress,
                deviceId: deviceId,
                deviceInfo: deviceInfo,
                locationLat: locationLat,
                locationLon: locationLon,
                method: method,
                serverConsentId: serverConsentId,
                syncStatus: syncStatus,
                syncAttempts: syncAttempts,
                lastSyncAttempt: lastSyncAttempt,
                syncError: syncError,
                createdAtLocal: createdAtLocal,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$UserConsentsTableProcessedTableManager =
    ProcessedTableManager<
      _$SafewordDatabase,
      $UserConsentsTable,
      UserConsent,
      $$UserConsentsTableFilterComposer,
      $$UserConsentsTableOrderingComposer,
      $$UserConsentsTableAnnotationComposer,
      $$UserConsentsTableCreateCompanionBuilder,
      $$UserConsentsTableUpdateCompanionBuilder,
      (
        UserConsent,
        BaseReferences<_$SafewordDatabase, $UserConsentsTable, UserConsent>,
      ),
      UserConsent,
      PrefetchHooks Function()
    >;
typedef $$UserAchievementsTableCreateCompanionBuilder =
    UserAchievementsCompanion Function({
      required String achievementId,
      required String userId,
      required String name,
      Value<String?> description,
      required DateTime earnedAt,
      Value<DateTime?> expires,
      Value<int> rowid,
    });
typedef $$UserAchievementsTableUpdateCompanionBuilder =
    UserAchievementsCompanion Function({
      Value<String> achievementId,
      Value<String> userId,
      Value<String> name,
      Value<String?> description,
      Value<DateTime> earnedAt,
      Value<DateTime?> expires,
      Value<int> rowid,
    });

class $$UserAchievementsTableFilterComposer
    extends Composer<_$SafewordDatabase, $UserAchievementsTable> {
  $$UserAchievementsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get achievementId => $composableBuilder(
    column: $table.achievementId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get earnedAt => $composableBuilder(
    column: $table.earnedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get expires => $composableBuilder(
    column: $table.expires,
    builder: (column) => ColumnFilters(column),
  );
}

class $$UserAchievementsTableOrderingComposer
    extends Composer<_$SafewordDatabase, $UserAchievementsTable> {
  $$UserAchievementsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get achievementId => $composableBuilder(
    column: $table.achievementId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get earnedAt => $composableBuilder(
    column: $table.earnedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get expires => $composableBuilder(
    column: $table.expires,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$UserAchievementsTableAnnotationComposer
    extends Composer<_$SafewordDatabase, $UserAchievementsTable> {
  $$UserAchievementsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get achievementId => $composableBuilder(
    column: $table.achievementId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get earnedAt =>
      $composableBuilder(column: $table.earnedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get expires =>
      $composableBuilder(column: $table.expires, builder: (column) => column);
}

class $$UserAchievementsTableTableManager
    extends
        RootTableManager<
          _$SafewordDatabase,
          $UserAchievementsTable,
          UserAchievement,
          $$UserAchievementsTableFilterComposer,
          $$UserAchievementsTableOrderingComposer,
          $$UserAchievementsTableAnnotationComposer,
          $$UserAchievementsTableCreateCompanionBuilder,
          $$UserAchievementsTableUpdateCompanionBuilder,
          (
            UserAchievement,
            BaseReferences<
              _$SafewordDatabase,
              $UserAchievementsTable,
              UserAchievement
            >,
          ),
          UserAchievement,
          PrefetchHooks Function()
        > {
  $$UserAchievementsTableTableManager(
    _$SafewordDatabase db,
    $UserAchievementsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$UserAchievementsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$UserAchievementsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$UserAchievementsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> achievementId = const Value.absent(),
                Value<String> userId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String?> description = const Value.absent(),
                Value<DateTime> earnedAt = const Value.absent(),
                Value<DateTime?> expires = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => UserAchievementsCompanion(
                achievementId: achievementId,
                userId: userId,
                name: name,
                description: description,
                earnedAt: earnedAt,
                expires: expires,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String achievementId,
                required String userId,
                required String name,
                Value<String?> description = const Value.absent(),
                required DateTime earnedAt,
                Value<DateTime?> expires = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => UserAchievementsCompanion.insert(
                achievementId: achievementId,
                userId: userId,
                name: name,
                description: description,
                earnedAt: earnedAt,
                expires: expires,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$UserAchievementsTableProcessedTableManager =
    ProcessedTableManager<
      _$SafewordDatabase,
      $UserAchievementsTable,
      UserAchievement,
      $$UserAchievementsTableFilterComposer,
      $$UserAchievementsTableOrderingComposer,
      $$UserAchievementsTableAnnotationComposer,
      $$UserAchievementsTableCreateCompanionBuilder,
      $$UserAchievementsTableUpdateCompanionBuilder,
      (
        UserAchievement,
        BaseReferences<
          _$SafewordDatabase,
          $UserAchievementsTable,
          UserAchievement
        >,
      ),
      UserAchievement,
      PrefetchHooks Function()
    >;
typedef $$ConsentSessionsTableCreateCompanionBuilder =
    ConsentSessionsCompanion Function({
      required String sessionId,
      required String userId,
      required String consentMode,
      Value<bool> practiceMode,
      required int initialScore,
      required int sessionFinalScore,
      required int sessionLow,
      Value<int?> userRatedFinalScore,
      Value<int?> partnerRatedFinalScore,
      Value<double?> timeWeightedScore,
      Value<String?> condomBreakageCheck,
      required DateTime startTime,
      required DateTime endTime,
      required int durationMs,
      Value<int?> locationId,
      Value<String?> notes,
      Value<int?> currentPartnerId,
      Value<bool> partnerVerificationRequired,
      Value<String?> partnerVerificationStatus,
      Value<String?> partnerSpecificSettings,
      Value<String?> retentionOverride,
      Value<DateTime?> scheduledPurgeDate,
      Value<DateTime?> viewedAt,
      Value<String?> afternoonAfterData,
      Value<String?> severityData,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });
typedef $$ConsentSessionsTableUpdateCompanionBuilder =
    ConsentSessionsCompanion Function({
      Value<String> sessionId,
      Value<String> userId,
      Value<String> consentMode,
      Value<bool> practiceMode,
      Value<int> initialScore,
      Value<int> sessionFinalScore,
      Value<int> sessionLow,
      Value<int?> userRatedFinalScore,
      Value<int?> partnerRatedFinalScore,
      Value<double?> timeWeightedScore,
      Value<String?> condomBreakageCheck,
      Value<DateTime> startTime,
      Value<DateTime> endTime,
      Value<int> durationMs,
      Value<int?> locationId,
      Value<String?> notes,
      Value<int?> currentPartnerId,
      Value<bool> partnerVerificationRequired,
      Value<String?> partnerVerificationStatus,
      Value<String?> partnerSpecificSettings,
      Value<String?> retentionOverride,
      Value<DateTime?> scheduledPurgeDate,
      Value<DateTime?> viewedAt,
      Value<String?> afternoonAfterData,
      Value<String?> severityData,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });

class $$ConsentSessionsTableFilterComposer
    extends Composer<_$SafewordDatabase, $ConsentSessionsTable> {
  $$ConsentSessionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get sessionId => $composableBuilder(
    column: $table.sessionId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get consentMode => $composableBuilder(
    column: $table.consentMode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get practiceMode => $composableBuilder(
    column: $table.practiceMode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get initialScore => $composableBuilder(
    column: $table.initialScore,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sessionFinalScore => $composableBuilder(
    column: $table.sessionFinalScore,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sessionLow => $composableBuilder(
    column: $table.sessionLow,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get userRatedFinalScore => $composableBuilder(
    column: $table.userRatedFinalScore,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get partnerRatedFinalScore => $composableBuilder(
    column: $table.partnerRatedFinalScore,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get timeWeightedScore => $composableBuilder(
    column: $table.timeWeightedScore,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get condomBreakageCheck => $composableBuilder(
    column: $table.condomBreakageCheck,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get startTime => $composableBuilder(
    column: $table.startTime,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get endTime => $composableBuilder(
    column: $table.endTime,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get locationId => $composableBuilder(
    column: $table.locationId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get currentPartnerId => $composableBuilder(
    column: $table.currentPartnerId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get partnerVerificationRequired => $composableBuilder(
    column: $table.partnerVerificationRequired,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get partnerVerificationStatus => $composableBuilder(
    column: $table.partnerVerificationStatus,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get partnerSpecificSettings => $composableBuilder(
    column: $table.partnerSpecificSettings,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get retentionOverride => $composableBuilder(
    column: $table.retentionOverride,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get scheduledPurgeDate => $composableBuilder(
    column: $table.scheduledPurgeDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get viewedAt => $composableBuilder(
    column: $table.viewedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get afternoonAfterData => $composableBuilder(
    column: $table.afternoonAfterData,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get severityData => $composableBuilder(
    column: $table.severityData,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ConsentSessionsTableOrderingComposer
    extends Composer<_$SafewordDatabase, $ConsentSessionsTable> {
  $$ConsentSessionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get sessionId => $composableBuilder(
    column: $table.sessionId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get consentMode => $composableBuilder(
    column: $table.consentMode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get practiceMode => $composableBuilder(
    column: $table.practiceMode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get initialScore => $composableBuilder(
    column: $table.initialScore,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sessionFinalScore => $composableBuilder(
    column: $table.sessionFinalScore,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sessionLow => $composableBuilder(
    column: $table.sessionLow,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get userRatedFinalScore => $composableBuilder(
    column: $table.userRatedFinalScore,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get partnerRatedFinalScore => $composableBuilder(
    column: $table.partnerRatedFinalScore,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get timeWeightedScore => $composableBuilder(
    column: $table.timeWeightedScore,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get condomBreakageCheck => $composableBuilder(
    column: $table.condomBreakageCheck,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get startTime => $composableBuilder(
    column: $table.startTime,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get endTime => $composableBuilder(
    column: $table.endTime,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get locationId => $composableBuilder(
    column: $table.locationId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get currentPartnerId => $composableBuilder(
    column: $table.currentPartnerId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get partnerVerificationRequired => $composableBuilder(
    column: $table.partnerVerificationRequired,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get partnerVerificationStatus => $composableBuilder(
    column: $table.partnerVerificationStatus,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get partnerSpecificSettings => $composableBuilder(
    column: $table.partnerSpecificSettings,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get retentionOverride => $composableBuilder(
    column: $table.retentionOverride,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get scheduledPurgeDate => $composableBuilder(
    column: $table.scheduledPurgeDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get viewedAt => $composableBuilder(
    column: $table.viewedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get afternoonAfterData => $composableBuilder(
    column: $table.afternoonAfterData,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get severityData => $composableBuilder(
    column: $table.severityData,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ConsentSessionsTableAnnotationComposer
    extends Composer<_$SafewordDatabase, $ConsentSessionsTable> {
  $$ConsentSessionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get sessionId =>
      $composableBuilder(column: $table.sessionId, builder: (column) => column);

  GeneratedColumn<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<String> get consentMode => $composableBuilder(
    column: $table.consentMode,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get practiceMode => $composableBuilder(
    column: $table.practiceMode,
    builder: (column) => column,
  );

  GeneratedColumn<int> get initialScore => $composableBuilder(
    column: $table.initialScore,
    builder: (column) => column,
  );

  GeneratedColumn<int> get sessionFinalScore => $composableBuilder(
    column: $table.sessionFinalScore,
    builder: (column) => column,
  );

  GeneratedColumn<int> get sessionLow => $composableBuilder(
    column: $table.sessionLow,
    builder: (column) => column,
  );

  GeneratedColumn<int> get userRatedFinalScore => $composableBuilder(
    column: $table.userRatedFinalScore,
    builder: (column) => column,
  );

  GeneratedColumn<int> get partnerRatedFinalScore => $composableBuilder(
    column: $table.partnerRatedFinalScore,
    builder: (column) => column,
  );

  GeneratedColumn<double> get timeWeightedScore => $composableBuilder(
    column: $table.timeWeightedScore,
    builder: (column) => column,
  );

  GeneratedColumn<String> get condomBreakageCheck => $composableBuilder(
    column: $table.condomBreakageCheck,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get startTime =>
      $composableBuilder(column: $table.startTime, builder: (column) => column);

  GeneratedColumn<DateTime> get endTime =>
      $composableBuilder(column: $table.endTime, builder: (column) => column);

  GeneratedColumn<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get locationId => $composableBuilder(
    column: $table.locationId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<int> get currentPartnerId => $composableBuilder(
    column: $table.currentPartnerId,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get partnerVerificationRequired => $composableBuilder(
    column: $table.partnerVerificationRequired,
    builder: (column) => column,
  );

  GeneratedColumn<String> get partnerVerificationStatus => $composableBuilder(
    column: $table.partnerVerificationStatus,
    builder: (column) => column,
  );

  GeneratedColumn<String> get partnerSpecificSettings => $composableBuilder(
    column: $table.partnerSpecificSettings,
    builder: (column) => column,
  );

  GeneratedColumn<String> get retentionOverride => $composableBuilder(
    column: $table.retentionOverride,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get scheduledPurgeDate => $composableBuilder(
    column: $table.scheduledPurgeDate,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get viewedAt =>
      $composableBuilder(column: $table.viewedAt, builder: (column) => column);

  GeneratedColumn<String> get afternoonAfterData => $composableBuilder(
    column: $table.afternoonAfterData,
    builder: (column) => column,
  );

  GeneratedColumn<String> get severityData => $composableBuilder(
    column: $table.severityData,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$ConsentSessionsTableTableManager
    extends
        RootTableManager<
          _$SafewordDatabase,
          $ConsentSessionsTable,
          ConsentSession,
          $$ConsentSessionsTableFilterComposer,
          $$ConsentSessionsTableOrderingComposer,
          $$ConsentSessionsTableAnnotationComposer,
          $$ConsentSessionsTableCreateCompanionBuilder,
          $$ConsentSessionsTableUpdateCompanionBuilder,
          (
            ConsentSession,
            BaseReferences<
              _$SafewordDatabase,
              $ConsentSessionsTable,
              ConsentSession
            >,
          ),
          ConsentSession,
          PrefetchHooks Function()
        > {
  $$ConsentSessionsTableTableManager(
    _$SafewordDatabase db,
    $ConsentSessionsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ConsentSessionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ConsentSessionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ConsentSessionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> sessionId = const Value.absent(),
                Value<String> userId = const Value.absent(),
                Value<String> consentMode = const Value.absent(),
                Value<bool> practiceMode = const Value.absent(),
                Value<int> initialScore = const Value.absent(),
                Value<int> sessionFinalScore = const Value.absent(),
                Value<int> sessionLow = const Value.absent(),
                Value<int?> userRatedFinalScore = const Value.absent(),
                Value<int?> partnerRatedFinalScore = const Value.absent(),
                Value<double?> timeWeightedScore = const Value.absent(),
                Value<String?> condomBreakageCheck = const Value.absent(),
                Value<DateTime> startTime = const Value.absent(),
                Value<DateTime> endTime = const Value.absent(),
                Value<int> durationMs = const Value.absent(),
                Value<int?> locationId = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<int?> currentPartnerId = const Value.absent(),
                Value<bool> partnerVerificationRequired = const Value.absent(),
                Value<String?> partnerVerificationStatus = const Value.absent(),
                Value<String?> partnerSpecificSettings = const Value.absent(),
                Value<String?> retentionOverride = const Value.absent(),
                Value<DateTime?> scheduledPurgeDate = const Value.absent(),
                Value<DateTime?> viewedAt = const Value.absent(),
                Value<String?> afternoonAfterData = const Value.absent(),
                Value<String?> severityData = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ConsentSessionsCompanion(
                sessionId: sessionId,
                userId: userId,
                consentMode: consentMode,
                practiceMode: practiceMode,
                initialScore: initialScore,
                sessionFinalScore: sessionFinalScore,
                sessionLow: sessionLow,
                userRatedFinalScore: userRatedFinalScore,
                partnerRatedFinalScore: partnerRatedFinalScore,
                timeWeightedScore: timeWeightedScore,
                condomBreakageCheck: condomBreakageCheck,
                startTime: startTime,
                endTime: endTime,
                durationMs: durationMs,
                locationId: locationId,
                notes: notes,
                currentPartnerId: currentPartnerId,
                partnerVerificationRequired: partnerVerificationRequired,
                partnerVerificationStatus: partnerVerificationStatus,
                partnerSpecificSettings: partnerSpecificSettings,
                retentionOverride: retentionOverride,
                scheduledPurgeDate: scheduledPurgeDate,
                viewedAt: viewedAt,
                afternoonAfterData: afternoonAfterData,
                severityData: severityData,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String sessionId,
                required String userId,
                required String consentMode,
                Value<bool> practiceMode = const Value.absent(),
                required int initialScore,
                required int sessionFinalScore,
                required int sessionLow,
                Value<int?> userRatedFinalScore = const Value.absent(),
                Value<int?> partnerRatedFinalScore = const Value.absent(),
                Value<double?> timeWeightedScore = const Value.absent(),
                Value<String?> condomBreakageCheck = const Value.absent(),
                required DateTime startTime,
                required DateTime endTime,
                required int durationMs,
                Value<int?> locationId = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<int?> currentPartnerId = const Value.absent(),
                Value<bool> partnerVerificationRequired = const Value.absent(),
                Value<String?> partnerVerificationStatus = const Value.absent(),
                Value<String?> partnerSpecificSettings = const Value.absent(),
                Value<String?> retentionOverride = const Value.absent(),
                Value<DateTime?> scheduledPurgeDate = const Value.absent(),
                Value<DateTime?> viewedAt = const Value.absent(),
                Value<String?> afternoonAfterData = const Value.absent(),
                Value<String?> severityData = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ConsentSessionsCompanion.insert(
                sessionId: sessionId,
                userId: userId,
                consentMode: consentMode,
                practiceMode: practiceMode,
                initialScore: initialScore,
                sessionFinalScore: sessionFinalScore,
                sessionLow: sessionLow,
                userRatedFinalScore: userRatedFinalScore,
                partnerRatedFinalScore: partnerRatedFinalScore,
                timeWeightedScore: timeWeightedScore,
                condomBreakageCheck: condomBreakageCheck,
                startTime: startTime,
                endTime: endTime,
                durationMs: durationMs,
                locationId: locationId,
                notes: notes,
                currentPartnerId: currentPartnerId,
                partnerVerificationRequired: partnerVerificationRequired,
                partnerVerificationStatus: partnerVerificationStatus,
                partnerSpecificSettings: partnerSpecificSettings,
                retentionOverride: retentionOverride,
                scheduledPurgeDate: scheduledPurgeDate,
                viewedAt: viewedAt,
                afternoonAfterData: afternoonAfterData,
                severityData: severityData,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ConsentSessionsTableProcessedTableManager =
    ProcessedTableManager<
      _$SafewordDatabase,
      $ConsentSessionsTable,
      ConsentSession,
      $$ConsentSessionsTableFilterComposer,
      $$ConsentSessionsTableOrderingComposer,
      $$ConsentSessionsTableAnnotationComposer,
      $$ConsentSessionsTableCreateCompanionBuilder,
      $$ConsentSessionsTableUpdateCompanionBuilder,
      (
        ConsentSession,
        BaseReferences<
          _$SafewordDatabase,
          $ConsentSessionsTable,
          ConsentSession
        >,
      ),
      ConsentSession,
      PrefetchHooks Function()
    >;
typedef $$SafewordEventsTableCreateCompanionBuilder =
    SafewordEventsCompanion Function({
      Value<int> eventId,
      required String sessionId,
      required String safeword,
      required DateTime timestamp,
      required int timepointMs,
      required int scoreBefore,
      required int scoreAfter,
      Value<String?> safewordType,
      Value<DateTime> createdAt,
    });
typedef $$SafewordEventsTableUpdateCompanionBuilder =
    SafewordEventsCompanion Function({
      Value<int> eventId,
      Value<String> sessionId,
      Value<String> safeword,
      Value<DateTime> timestamp,
      Value<int> timepointMs,
      Value<int> scoreBefore,
      Value<int> scoreAfter,
      Value<String?> safewordType,
      Value<DateTime> createdAt,
    });

class $$SafewordEventsTableFilterComposer
    extends Composer<_$SafewordDatabase, $SafewordEventsTable> {
  $$SafewordEventsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get eventId => $composableBuilder(
    column: $table.eventId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sessionId => $composableBuilder(
    column: $table.sessionId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get safeword => $composableBuilder(
    column: $table.safeword,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get timestamp => $composableBuilder(
    column: $table.timestamp,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get timepointMs => $composableBuilder(
    column: $table.timepointMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get scoreBefore => $composableBuilder(
    column: $table.scoreBefore,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get scoreAfter => $composableBuilder(
    column: $table.scoreAfter,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get safewordType => $composableBuilder(
    column: $table.safewordType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SafewordEventsTableOrderingComposer
    extends Composer<_$SafewordDatabase, $SafewordEventsTable> {
  $$SafewordEventsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get eventId => $composableBuilder(
    column: $table.eventId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sessionId => $composableBuilder(
    column: $table.sessionId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get safeword => $composableBuilder(
    column: $table.safeword,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get timestamp => $composableBuilder(
    column: $table.timestamp,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get timepointMs => $composableBuilder(
    column: $table.timepointMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get scoreBefore => $composableBuilder(
    column: $table.scoreBefore,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get scoreAfter => $composableBuilder(
    column: $table.scoreAfter,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get safewordType => $composableBuilder(
    column: $table.safewordType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SafewordEventsTableAnnotationComposer
    extends Composer<_$SafewordDatabase, $SafewordEventsTable> {
  $$SafewordEventsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get eventId =>
      $composableBuilder(column: $table.eventId, builder: (column) => column);

  GeneratedColumn<String> get sessionId =>
      $composableBuilder(column: $table.sessionId, builder: (column) => column);

  GeneratedColumn<String> get safeword =>
      $composableBuilder(column: $table.safeword, builder: (column) => column);

  GeneratedColumn<DateTime> get timestamp =>
      $composableBuilder(column: $table.timestamp, builder: (column) => column);

  GeneratedColumn<int> get timepointMs => $composableBuilder(
    column: $table.timepointMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get scoreBefore => $composableBuilder(
    column: $table.scoreBefore,
    builder: (column) => column,
  );

  GeneratedColumn<int> get scoreAfter => $composableBuilder(
    column: $table.scoreAfter,
    builder: (column) => column,
  );

  GeneratedColumn<String> get safewordType => $composableBuilder(
    column: $table.safewordType,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$SafewordEventsTableTableManager
    extends
        RootTableManager<
          _$SafewordDatabase,
          $SafewordEventsTable,
          SafewordEventRecord,
          $$SafewordEventsTableFilterComposer,
          $$SafewordEventsTableOrderingComposer,
          $$SafewordEventsTableAnnotationComposer,
          $$SafewordEventsTableCreateCompanionBuilder,
          $$SafewordEventsTableUpdateCompanionBuilder,
          (
            SafewordEventRecord,
            BaseReferences<
              _$SafewordDatabase,
              $SafewordEventsTable,
              SafewordEventRecord
            >,
          ),
          SafewordEventRecord,
          PrefetchHooks Function()
        > {
  $$SafewordEventsTableTableManager(
    _$SafewordDatabase db,
    $SafewordEventsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SafewordEventsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SafewordEventsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SafewordEventsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> eventId = const Value.absent(),
                Value<String> sessionId = const Value.absent(),
                Value<String> safeword = const Value.absent(),
                Value<DateTime> timestamp = const Value.absent(),
                Value<int> timepointMs = const Value.absent(),
                Value<int> scoreBefore = const Value.absent(),
                Value<int> scoreAfter = const Value.absent(),
                Value<String?> safewordType = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => SafewordEventsCompanion(
                eventId: eventId,
                sessionId: sessionId,
                safeword: safeword,
                timestamp: timestamp,
                timepointMs: timepointMs,
                scoreBefore: scoreBefore,
                scoreAfter: scoreAfter,
                safewordType: safewordType,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> eventId = const Value.absent(),
                required String sessionId,
                required String safeword,
                required DateTime timestamp,
                required int timepointMs,
                required int scoreBefore,
                required int scoreAfter,
                Value<String?> safewordType = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => SafewordEventsCompanion.insert(
                eventId: eventId,
                sessionId: sessionId,
                safeword: safeword,
                timestamp: timestamp,
                timepointMs: timepointMs,
                scoreBefore: scoreBefore,
                scoreAfter: scoreAfter,
                safewordType: safewordType,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SafewordEventsTableProcessedTableManager =
    ProcessedTableManager<
      _$SafewordDatabase,
      $SafewordEventsTable,
      SafewordEventRecord,
      $$SafewordEventsTableFilterComposer,
      $$SafewordEventsTableOrderingComposer,
      $$SafewordEventsTableAnnotationComposer,
      $$SafewordEventsTableCreateCompanionBuilder,
      $$SafewordEventsTableUpdateCompanionBuilder,
      (
        SafewordEventRecord,
        BaseReferences<
          _$SafewordDatabase,
          $SafewordEventsTable,
          SafewordEventRecord
        >,
      ),
      SafewordEventRecord,
      PrefetchHooks Function()
    >;
typedef $$ConflictRecordingsTableCreateCompanionBuilder =
    ConflictRecordingsCompanion Function({
      Value<int> recordingId,
      required String sessionId,
      required String filePath,
      Value<String> displayName,
      required DateTime recordingStart,
      Value<DateTime?> recordingEnd,
      Value<int?> fileSizeBytes,
      Value<DateTime> createdAt,
    });
typedef $$ConflictRecordingsTableUpdateCompanionBuilder =
    ConflictRecordingsCompanion Function({
      Value<int> recordingId,
      Value<String> sessionId,
      Value<String> filePath,
      Value<String> displayName,
      Value<DateTime> recordingStart,
      Value<DateTime?> recordingEnd,
      Value<int?> fileSizeBytes,
      Value<DateTime> createdAt,
    });

class $$ConflictRecordingsTableFilterComposer
    extends Composer<_$SafewordDatabase, $ConflictRecordingsTable> {
  $$ConflictRecordingsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get recordingId => $composableBuilder(
    column: $table.recordingId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sessionId => $composableBuilder(
    column: $table.sessionId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get filePath => $composableBuilder(
    column: $table.filePath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get recordingStart => $composableBuilder(
    column: $table.recordingStart,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get recordingEnd => $composableBuilder(
    column: $table.recordingEnd,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get fileSizeBytes => $composableBuilder(
    column: $table.fileSizeBytes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ConflictRecordingsTableOrderingComposer
    extends Composer<_$SafewordDatabase, $ConflictRecordingsTable> {
  $$ConflictRecordingsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get recordingId => $composableBuilder(
    column: $table.recordingId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sessionId => $composableBuilder(
    column: $table.sessionId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get filePath => $composableBuilder(
    column: $table.filePath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get recordingStart => $composableBuilder(
    column: $table.recordingStart,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get recordingEnd => $composableBuilder(
    column: $table.recordingEnd,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get fileSizeBytes => $composableBuilder(
    column: $table.fileSizeBytes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ConflictRecordingsTableAnnotationComposer
    extends Composer<_$SafewordDatabase, $ConflictRecordingsTable> {
  $$ConflictRecordingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get recordingId => $composableBuilder(
    column: $table.recordingId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get sessionId =>
      $composableBuilder(column: $table.sessionId, builder: (column) => column);

  GeneratedColumn<String> get filePath =>
      $composableBuilder(column: $table.filePath, builder: (column) => column);

  GeneratedColumn<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get recordingStart => $composableBuilder(
    column: $table.recordingStart,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get recordingEnd => $composableBuilder(
    column: $table.recordingEnd,
    builder: (column) => column,
  );

  GeneratedColumn<int> get fileSizeBytes => $composableBuilder(
    column: $table.fileSizeBytes,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$ConflictRecordingsTableTableManager
    extends
        RootTableManager<
          _$SafewordDatabase,
          $ConflictRecordingsTable,
          ConflictRecording,
          $$ConflictRecordingsTableFilterComposer,
          $$ConflictRecordingsTableOrderingComposer,
          $$ConflictRecordingsTableAnnotationComposer,
          $$ConflictRecordingsTableCreateCompanionBuilder,
          $$ConflictRecordingsTableUpdateCompanionBuilder,
          (
            ConflictRecording,
            BaseReferences<
              _$SafewordDatabase,
              $ConflictRecordingsTable,
              ConflictRecording
            >,
          ),
          ConflictRecording,
          PrefetchHooks Function()
        > {
  $$ConflictRecordingsTableTableManager(
    _$SafewordDatabase db,
    $ConflictRecordingsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ConflictRecordingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ConflictRecordingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ConflictRecordingsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> recordingId = const Value.absent(),
                Value<String> sessionId = const Value.absent(),
                Value<String> filePath = const Value.absent(),
                Value<String> displayName = const Value.absent(),
                Value<DateTime> recordingStart = const Value.absent(),
                Value<DateTime?> recordingEnd = const Value.absent(),
                Value<int?> fileSizeBytes = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => ConflictRecordingsCompanion(
                recordingId: recordingId,
                sessionId: sessionId,
                filePath: filePath,
                displayName: displayName,
                recordingStart: recordingStart,
                recordingEnd: recordingEnd,
                fileSizeBytes: fileSizeBytes,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> recordingId = const Value.absent(),
                required String sessionId,
                required String filePath,
                Value<String> displayName = const Value.absent(),
                required DateTime recordingStart,
                Value<DateTime?> recordingEnd = const Value.absent(),
                Value<int?> fileSizeBytes = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => ConflictRecordingsCompanion.insert(
                recordingId: recordingId,
                sessionId: sessionId,
                filePath: filePath,
                displayName: displayName,
                recordingStart: recordingStart,
                recordingEnd: recordingEnd,
                fileSizeBytes: fileSizeBytes,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ConflictRecordingsTableProcessedTableManager =
    ProcessedTableManager<
      _$SafewordDatabase,
      $ConflictRecordingsTable,
      ConflictRecording,
      $$ConflictRecordingsTableFilterComposer,
      $$ConflictRecordingsTableOrderingComposer,
      $$ConflictRecordingsTableAnnotationComposer,
      $$ConflictRecordingsTableCreateCompanionBuilder,
      $$ConflictRecordingsTableUpdateCompanionBuilder,
      (
        ConflictRecording,
        BaseReferences<
          _$SafewordDatabase,
          $ConflictRecordingsTable,
          ConflictRecording
        >,
      ),
      ConflictRecording,
      PrefetchHooks Function()
    >;
typedef $$PartnersTableCreateCompanionBuilder =
    PartnersCompanion Function({
      Value<int> partnerId,
      Value<int?> globalPartnerId,
      required String userId,
      required String displayName,
      Value<String?> realName,
      Value<String?> preferredPronouns,
      Value<String?> bio,
      Value<DateTime?> dateOfBirth,
      Value<String?> ageRange,
      Value<String?> phoneNumber,
      Value<String?> emailAddress,
      Value<bool> emergencyContact,
      Value<int> verificationLevel,
      Value<String?> verificationMethod,
      Value<DateTime?> verificationTimestamp,
      Value<DateTime?> verificationExpiry,
      Value<double> trustScore,
      Value<String?> profilePhotoUrl,
      Value<String?> profilePhotos,
      Value<String?> socialMediaHandles,
      Value<String?> accessibilityNeeds,
      Value<String?> communicationPreferences,
      Value<String?> privacySettings,
      Value<String> relationshipStatus,
      Value<String> relationshipType,
      Value<DateTime?> relationshipStartDate,
      Value<String?> relationshipNotes,
      Value<bool> isCurrentPartner,
      Value<bool> practiceMode,
      Value<int> totalSessions,
      Value<String?> consentSettingsMetadata,
      Value<String> syncStatus,
      Value<DateTime?> lastSyncAttempt,
      Value<String?> syncError,
      Value<String?> retentionOverride,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
    });
typedef $$PartnersTableUpdateCompanionBuilder =
    PartnersCompanion Function({
      Value<int> partnerId,
      Value<int?> globalPartnerId,
      Value<String> userId,
      Value<String> displayName,
      Value<String?> realName,
      Value<String?> preferredPronouns,
      Value<String?> bio,
      Value<DateTime?> dateOfBirth,
      Value<String?> ageRange,
      Value<String?> phoneNumber,
      Value<String?> emailAddress,
      Value<bool> emergencyContact,
      Value<int> verificationLevel,
      Value<String?> verificationMethod,
      Value<DateTime?> verificationTimestamp,
      Value<DateTime?> verificationExpiry,
      Value<double> trustScore,
      Value<String?> profilePhotoUrl,
      Value<String?> profilePhotos,
      Value<String?> socialMediaHandles,
      Value<String?> accessibilityNeeds,
      Value<String?> communicationPreferences,
      Value<String?> privacySettings,
      Value<String> relationshipStatus,
      Value<String> relationshipType,
      Value<DateTime?> relationshipStartDate,
      Value<String?> relationshipNotes,
      Value<bool> isCurrentPartner,
      Value<bool> practiceMode,
      Value<int> totalSessions,
      Value<String?> consentSettingsMetadata,
      Value<String> syncStatus,
      Value<DateTime?> lastSyncAttempt,
      Value<String?> syncError,
      Value<String?> retentionOverride,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
    });

class $$PartnersTableFilterComposer
    extends Composer<_$SafewordDatabase, $PartnersTable> {
  $$PartnersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get partnerId => $composableBuilder(
    column: $table.partnerId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get globalPartnerId => $composableBuilder(
    column: $table.globalPartnerId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get realName => $composableBuilder(
    column: $table.realName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get preferredPronouns => $composableBuilder(
    column: $table.preferredPronouns,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get bio => $composableBuilder(
    column: $table.bio,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get dateOfBirth => $composableBuilder(
    column: $table.dateOfBirth,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ageRange => $composableBuilder(
    column: $table.ageRange,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get phoneNumber => $composableBuilder(
    column: $table.phoneNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get emailAddress => $composableBuilder(
    column: $table.emailAddress,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get emergencyContact => $composableBuilder(
    column: $table.emergencyContact,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get verificationLevel => $composableBuilder(
    column: $table.verificationLevel,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get verificationMethod => $composableBuilder(
    column: $table.verificationMethod,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get verificationTimestamp => $composableBuilder(
    column: $table.verificationTimestamp,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get verificationExpiry => $composableBuilder(
    column: $table.verificationExpiry,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get trustScore => $composableBuilder(
    column: $table.trustScore,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get profilePhotoUrl => $composableBuilder(
    column: $table.profilePhotoUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get profilePhotos => $composableBuilder(
    column: $table.profilePhotos,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get socialMediaHandles => $composableBuilder(
    column: $table.socialMediaHandles,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get accessibilityNeeds => $composableBuilder(
    column: $table.accessibilityNeeds,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get communicationPreferences => $composableBuilder(
    column: $table.communicationPreferences,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get privacySettings => $composableBuilder(
    column: $table.privacySettings,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get relationshipStatus => $composableBuilder(
    column: $table.relationshipStatus,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get relationshipType => $composableBuilder(
    column: $table.relationshipType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get relationshipStartDate => $composableBuilder(
    column: $table.relationshipStartDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get relationshipNotes => $composableBuilder(
    column: $table.relationshipNotes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isCurrentPartner => $composableBuilder(
    column: $table.isCurrentPartner,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get practiceMode => $composableBuilder(
    column: $table.practiceMode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get totalSessions => $composableBuilder(
    column: $table.totalSessions,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get consentSettingsMetadata => $composableBuilder(
    column: $table.consentSettingsMetadata,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastSyncAttempt => $composableBuilder(
    column: $table.lastSyncAttempt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get syncError => $composableBuilder(
    column: $table.syncError,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get retentionOverride => $composableBuilder(
    column: $table.retentionOverride,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PartnersTableOrderingComposer
    extends Composer<_$SafewordDatabase, $PartnersTable> {
  $$PartnersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get partnerId => $composableBuilder(
    column: $table.partnerId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get globalPartnerId => $composableBuilder(
    column: $table.globalPartnerId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get realName => $composableBuilder(
    column: $table.realName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get preferredPronouns => $composableBuilder(
    column: $table.preferredPronouns,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get bio => $composableBuilder(
    column: $table.bio,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get dateOfBirth => $composableBuilder(
    column: $table.dateOfBirth,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ageRange => $composableBuilder(
    column: $table.ageRange,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get phoneNumber => $composableBuilder(
    column: $table.phoneNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get emailAddress => $composableBuilder(
    column: $table.emailAddress,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get emergencyContact => $composableBuilder(
    column: $table.emergencyContact,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get verificationLevel => $composableBuilder(
    column: $table.verificationLevel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get verificationMethod => $composableBuilder(
    column: $table.verificationMethod,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get verificationTimestamp => $composableBuilder(
    column: $table.verificationTimestamp,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get verificationExpiry => $composableBuilder(
    column: $table.verificationExpiry,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get trustScore => $composableBuilder(
    column: $table.trustScore,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get profilePhotoUrl => $composableBuilder(
    column: $table.profilePhotoUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get profilePhotos => $composableBuilder(
    column: $table.profilePhotos,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get socialMediaHandles => $composableBuilder(
    column: $table.socialMediaHandles,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get accessibilityNeeds => $composableBuilder(
    column: $table.accessibilityNeeds,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get communicationPreferences => $composableBuilder(
    column: $table.communicationPreferences,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get privacySettings => $composableBuilder(
    column: $table.privacySettings,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get relationshipStatus => $composableBuilder(
    column: $table.relationshipStatus,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get relationshipType => $composableBuilder(
    column: $table.relationshipType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get relationshipStartDate => $composableBuilder(
    column: $table.relationshipStartDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get relationshipNotes => $composableBuilder(
    column: $table.relationshipNotes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isCurrentPartner => $composableBuilder(
    column: $table.isCurrentPartner,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get practiceMode => $composableBuilder(
    column: $table.practiceMode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get totalSessions => $composableBuilder(
    column: $table.totalSessions,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get consentSettingsMetadata => $composableBuilder(
    column: $table.consentSettingsMetadata,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastSyncAttempt => $composableBuilder(
    column: $table.lastSyncAttempt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get syncError => $composableBuilder(
    column: $table.syncError,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get retentionOverride => $composableBuilder(
    column: $table.retentionOverride,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PartnersTableAnnotationComposer
    extends Composer<_$SafewordDatabase, $PartnersTable> {
  $$PartnersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get partnerId =>
      $composableBuilder(column: $table.partnerId, builder: (column) => column);

  GeneratedColumn<int> get globalPartnerId => $composableBuilder(
    column: $table.globalPartnerId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get realName =>
      $composableBuilder(column: $table.realName, builder: (column) => column);

  GeneratedColumn<String> get preferredPronouns => $composableBuilder(
    column: $table.preferredPronouns,
    builder: (column) => column,
  );

  GeneratedColumn<String> get bio =>
      $composableBuilder(column: $table.bio, builder: (column) => column);

  GeneratedColumn<DateTime> get dateOfBirth => $composableBuilder(
    column: $table.dateOfBirth,
    builder: (column) => column,
  );

  GeneratedColumn<String> get ageRange =>
      $composableBuilder(column: $table.ageRange, builder: (column) => column);

  GeneratedColumn<String> get phoneNumber => $composableBuilder(
    column: $table.phoneNumber,
    builder: (column) => column,
  );

  GeneratedColumn<String> get emailAddress => $composableBuilder(
    column: $table.emailAddress,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get emergencyContact => $composableBuilder(
    column: $table.emergencyContact,
    builder: (column) => column,
  );

  GeneratedColumn<int> get verificationLevel => $composableBuilder(
    column: $table.verificationLevel,
    builder: (column) => column,
  );

  GeneratedColumn<String> get verificationMethod => $composableBuilder(
    column: $table.verificationMethod,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get verificationTimestamp => $composableBuilder(
    column: $table.verificationTimestamp,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get verificationExpiry => $composableBuilder(
    column: $table.verificationExpiry,
    builder: (column) => column,
  );

  GeneratedColumn<double> get trustScore => $composableBuilder(
    column: $table.trustScore,
    builder: (column) => column,
  );

  GeneratedColumn<String> get profilePhotoUrl => $composableBuilder(
    column: $table.profilePhotoUrl,
    builder: (column) => column,
  );

  GeneratedColumn<String> get profilePhotos => $composableBuilder(
    column: $table.profilePhotos,
    builder: (column) => column,
  );

  GeneratedColumn<String> get socialMediaHandles => $composableBuilder(
    column: $table.socialMediaHandles,
    builder: (column) => column,
  );

  GeneratedColumn<String> get accessibilityNeeds => $composableBuilder(
    column: $table.accessibilityNeeds,
    builder: (column) => column,
  );

  GeneratedColumn<String> get communicationPreferences => $composableBuilder(
    column: $table.communicationPreferences,
    builder: (column) => column,
  );

  GeneratedColumn<String> get privacySettings => $composableBuilder(
    column: $table.privacySettings,
    builder: (column) => column,
  );

  GeneratedColumn<String> get relationshipStatus => $composableBuilder(
    column: $table.relationshipStatus,
    builder: (column) => column,
  );

  GeneratedColumn<String> get relationshipType => $composableBuilder(
    column: $table.relationshipType,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get relationshipStartDate => $composableBuilder(
    column: $table.relationshipStartDate,
    builder: (column) => column,
  );

  GeneratedColumn<String> get relationshipNotes => $composableBuilder(
    column: $table.relationshipNotes,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isCurrentPartner => $composableBuilder(
    column: $table.isCurrentPartner,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get practiceMode => $composableBuilder(
    column: $table.practiceMode,
    builder: (column) => column,
  );

  GeneratedColumn<int> get totalSessions => $composableBuilder(
    column: $table.totalSessions,
    builder: (column) => column,
  );

  GeneratedColumn<String> get consentSettingsMetadata => $composableBuilder(
    column: $table.consentSettingsMetadata,
    builder: (column) => column,
  );

  GeneratedColumn<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get lastSyncAttempt => $composableBuilder(
    column: $table.lastSyncAttempt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get syncError =>
      $composableBuilder(column: $table.syncError, builder: (column) => column);

  GeneratedColumn<String> get retentionOverride => $composableBuilder(
    column: $table.retentionOverride,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$PartnersTableTableManager
    extends
        RootTableManager<
          _$SafewordDatabase,
          $PartnersTable,
          Partner,
          $$PartnersTableFilterComposer,
          $$PartnersTableOrderingComposer,
          $$PartnersTableAnnotationComposer,
          $$PartnersTableCreateCompanionBuilder,
          $$PartnersTableUpdateCompanionBuilder,
          (
            Partner,
            BaseReferences<_$SafewordDatabase, $PartnersTable, Partner>,
          ),
          Partner,
          PrefetchHooks Function()
        > {
  $$PartnersTableTableManager(_$SafewordDatabase db, $PartnersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PartnersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PartnersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PartnersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> partnerId = const Value.absent(),
                Value<int?> globalPartnerId = const Value.absent(),
                Value<String> userId = const Value.absent(),
                Value<String> displayName = const Value.absent(),
                Value<String?> realName = const Value.absent(),
                Value<String?> preferredPronouns = const Value.absent(),
                Value<String?> bio = const Value.absent(),
                Value<DateTime?> dateOfBirth = const Value.absent(),
                Value<String?> ageRange = const Value.absent(),
                Value<String?> phoneNumber = const Value.absent(),
                Value<String?> emailAddress = const Value.absent(),
                Value<bool> emergencyContact = const Value.absent(),
                Value<int> verificationLevel = const Value.absent(),
                Value<String?> verificationMethod = const Value.absent(),
                Value<DateTime?> verificationTimestamp = const Value.absent(),
                Value<DateTime?> verificationExpiry = const Value.absent(),
                Value<double> trustScore = const Value.absent(),
                Value<String?> profilePhotoUrl = const Value.absent(),
                Value<String?> profilePhotos = const Value.absent(),
                Value<String?> socialMediaHandles = const Value.absent(),
                Value<String?> accessibilityNeeds = const Value.absent(),
                Value<String?> communicationPreferences = const Value.absent(),
                Value<String?> privacySettings = const Value.absent(),
                Value<String> relationshipStatus = const Value.absent(),
                Value<String> relationshipType = const Value.absent(),
                Value<DateTime?> relationshipStartDate = const Value.absent(),
                Value<String?> relationshipNotes = const Value.absent(),
                Value<bool> isCurrentPartner = const Value.absent(),
                Value<bool> practiceMode = const Value.absent(),
                Value<int> totalSessions = const Value.absent(),
                Value<String?> consentSettingsMetadata = const Value.absent(),
                Value<String> syncStatus = const Value.absent(),
                Value<DateTime?> lastSyncAttempt = const Value.absent(),
                Value<String?> syncError = const Value.absent(),
                Value<String?> retentionOverride = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => PartnersCompanion(
                partnerId: partnerId,
                globalPartnerId: globalPartnerId,
                userId: userId,
                displayName: displayName,
                realName: realName,
                preferredPronouns: preferredPronouns,
                bio: bio,
                dateOfBirth: dateOfBirth,
                ageRange: ageRange,
                phoneNumber: phoneNumber,
                emailAddress: emailAddress,
                emergencyContact: emergencyContact,
                verificationLevel: verificationLevel,
                verificationMethod: verificationMethod,
                verificationTimestamp: verificationTimestamp,
                verificationExpiry: verificationExpiry,
                trustScore: trustScore,
                profilePhotoUrl: profilePhotoUrl,
                profilePhotos: profilePhotos,
                socialMediaHandles: socialMediaHandles,
                accessibilityNeeds: accessibilityNeeds,
                communicationPreferences: communicationPreferences,
                privacySettings: privacySettings,
                relationshipStatus: relationshipStatus,
                relationshipType: relationshipType,
                relationshipStartDate: relationshipStartDate,
                relationshipNotes: relationshipNotes,
                isCurrentPartner: isCurrentPartner,
                practiceMode: practiceMode,
                totalSessions: totalSessions,
                consentSettingsMetadata: consentSettingsMetadata,
                syncStatus: syncStatus,
                lastSyncAttempt: lastSyncAttempt,
                syncError: syncError,
                retentionOverride: retentionOverride,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> partnerId = const Value.absent(),
                Value<int?> globalPartnerId = const Value.absent(),
                required String userId,
                required String displayName,
                Value<String?> realName = const Value.absent(),
                Value<String?> preferredPronouns = const Value.absent(),
                Value<String?> bio = const Value.absent(),
                Value<DateTime?> dateOfBirth = const Value.absent(),
                Value<String?> ageRange = const Value.absent(),
                Value<String?> phoneNumber = const Value.absent(),
                Value<String?> emailAddress = const Value.absent(),
                Value<bool> emergencyContact = const Value.absent(),
                Value<int> verificationLevel = const Value.absent(),
                Value<String?> verificationMethod = const Value.absent(),
                Value<DateTime?> verificationTimestamp = const Value.absent(),
                Value<DateTime?> verificationExpiry = const Value.absent(),
                Value<double> trustScore = const Value.absent(),
                Value<String?> profilePhotoUrl = const Value.absent(),
                Value<String?> profilePhotos = const Value.absent(),
                Value<String?> socialMediaHandles = const Value.absent(),
                Value<String?> accessibilityNeeds = const Value.absent(),
                Value<String?> communicationPreferences = const Value.absent(),
                Value<String?> privacySettings = const Value.absent(),
                Value<String> relationshipStatus = const Value.absent(),
                Value<String> relationshipType = const Value.absent(),
                Value<DateTime?> relationshipStartDate = const Value.absent(),
                Value<String?> relationshipNotes = const Value.absent(),
                Value<bool> isCurrentPartner = const Value.absent(),
                Value<bool> practiceMode = const Value.absent(),
                Value<int> totalSessions = const Value.absent(),
                Value<String?> consentSettingsMetadata = const Value.absent(),
                Value<String> syncStatus = const Value.absent(),
                Value<DateTime?> lastSyncAttempt = const Value.absent(),
                Value<String?> syncError = const Value.absent(),
                Value<String?> retentionOverride = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => PartnersCompanion.insert(
                partnerId: partnerId,
                globalPartnerId: globalPartnerId,
                userId: userId,
                displayName: displayName,
                realName: realName,
                preferredPronouns: preferredPronouns,
                bio: bio,
                dateOfBirth: dateOfBirth,
                ageRange: ageRange,
                phoneNumber: phoneNumber,
                emailAddress: emailAddress,
                emergencyContact: emergencyContact,
                verificationLevel: verificationLevel,
                verificationMethod: verificationMethod,
                verificationTimestamp: verificationTimestamp,
                verificationExpiry: verificationExpiry,
                trustScore: trustScore,
                profilePhotoUrl: profilePhotoUrl,
                profilePhotos: profilePhotos,
                socialMediaHandles: socialMediaHandles,
                accessibilityNeeds: accessibilityNeeds,
                communicationPreferences: communicationPreferences,
                privacySettings: privacySettings,
                relationshipStatus: relationshipStatus,
                relationshipType: relationshipType,
                relationshipStartDate: relationshipStartDate,
                relationshipNotes: relationshipNotes,
                isCurrentPartner: isCurrentPartner,
                practiceMode: practiceMode,
                totalSessions: totalSessions,
                consentSettingsMetadata: consentSettingsMetadata,
                syncStatus: syncStatus,
                lastSyncAttempt: lastSyncAttempt,
                syncError: syncError,
                retentionOverride: retentionOverride,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PartnersTableProcessedTableManager =
    ProcessedTableManager<
      _$SafewordDatabase,
      $PartnersTable,
      Partner,
      $$PartnersTableFilterComposer,
      $$PartnersTableOrderingComposer,
      $$PartnersTableAnnotationComposer,
      $$PartnersTableCreateCompanionBuilder,
      $$PartnersTableUpdateCompanionBuilder,
      (Partner, BaseReferences<_$SafewordDatabase, $PartnersTable, Partner>),
      Partner,
      PrefetchHooks Function()
    >;
typedef $$PartnerVerificationsTableCreateCompanionBuilder =
    PartnerVerificationsCompanion Function({
      Value<int> verificationId,
      required int partnerId,
      required String verificationType,
      required String verificationStatus,
      Value<String?> verificationData,
      Value<String?> verifiedBy,
      Value<DateTime?> verifiedAt,
      Value<DateTime?> expiresAt,
      Value<String?> verificationNotes,
      Value<DateTime> createdAt,
    });
typedef $$PartnerVerificationsTableUpdateCompanionBuilder =
    PartnerVerificationsCompanion Function({
      Value<int> verificationId,
      Value<int> partnerId,
      Value<String> verificationType,
      Value<String> verificationStatus,
      Value<String?> verificationData,
      Value<String?> verifiedBy,
      Value<DateTime?> verifiedAt,
      Value<DateTime?> expiresAt,
      Value<String?> verificationNotes,
      Value<DateTime> createdAt,
    });

class $$PartnerVerificationsTableFilterComposer
    extends Composer<_$SafewordDatabase, $PartnerVerificationsTable> {
  $$PartnerVerificationsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get verificationId => $composableBuilder(
    column: $table.verificationId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get partnerId => $composableBuilder(
    column: $table.partnerId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get verificationType => $composableBuilder(
    column: $table.verificationType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get verificationStatus => $composableBuilder(
    column: $table.verificationStatus,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get verificationData => $composableBuilder(
    column: $table.verificationData,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get verifiedBy => $composableBuilder(
    column: $table.verifiedBy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get verifiedAt => $composableBuilder(
    column: $table.verifiedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get expiresAt => $composableBuilder(
    column: $table.expiresAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get verificationNotes => $composableBuilder(
    column: $table.verificationNotes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PartnerVerificationsTableOrderingComposer
    extends Composer<_$SafewordDatabase, $PartnerVerificationsTable> {
  $$PartnerVerificationsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get verificationId => $composableBuilder(
    column: $table.verificationId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get partnerId => $composableBuilder(
    column: $table.partnerId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get verificationType => $composableBuilder(
    column: $table.verificationType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get verificationStatus => $composableBuilder(
    column: $table.verificationStatus,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get verificationData => $composableBuilder(
    column: $table.verificationData,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get verifiedBy => $composableBuilder(
    column: $table.verifiedBy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get verifiedAt => $composableBuilder(
    column: $table.verifiedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get expiresAt => $composableBuilder(
    column: $table.expiresAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get verificationNotes => $composableBuilder(
    column: $table.verificationNotes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PartnerVerificationsTableAnnotationComposer
    extends Composer<_$SafewordDatabase, $PartnerVerificationsTable> {
  $$PartnerVerificationsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get verificationId => $composableBuilder(
    column: $table.verificationId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get partnerId =>
      $composableBuilder(column: $table.partnerId, builder: (column) => column);

  GeneratedColumn<String> get verificationType => $composableBuilder(
    column: $table.verificationType,
    builder: (column) => column,
  );

  GeneratedColumn<String> get verificationStatus => $composableBuilder(
    column: $table.verificationStatus,
    builder: (column) => column,
  );

  GeneratedColumn<String> get verificationData => $composableBuilder(
    column: $table.verificationData,
    builder: (column) => column,
  );

  GeneratedColumn<String> get verifiedBy => $composableBuilder(
    column: $table.verifiedBy,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get verifiedAt => $composableBuilder(
    column: $table.verifiedAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get expiresAt =>
      $composableBuilder(column: $table.expiresAt, builder: (column) => column);

  GeneratedColumn<String> get verificationNotes => $composableBuilder(
    column: $table.verificationNotes,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$PartnerVerificationsTableTableManager
    extends
        RootTableManager<
          _$SafewordDatabase,
          $PartnerVerificationsTable,
          PartnerVerification,
          $$PartnerVerificationsTableFilterComposer,
          $$PartnerVerificationsTableOrderingComposer,
          $$PartnerVerificationsTableAnnotationComposer,
          $$PartnerVerificationsTableCreateCompanionBuilder,
          $$PartnerVerificationsTableUpdateCompanionBuilder,
          (
            PartnerVerification,
            BaseReferences<
              _$SafewordDatabase,
              $PartnerVerificationsTable,
              PartnerVerification
            >,
          ),
          PartnerVerification,
          PrefetchHooks Function()
        > {
  $$PartnerVerificationsTableTableManager(
    _$SafewordDatabase db,
    $PartnerVerificationsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PartnerVerificationsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PartnerVerificationsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$PartnerVerificationsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> verificationId = const Value.absent(),
                Value<int> partnerId = const Value.absent(),
                Value<String> verificationType = const Value.absent(),
                Value<String> verificationStatus = const Value.absent(),
                Value<String?> verificationData = const Value.absent(),
                Value<String?> verifiedBy = const Value.absent(),
                Value<DateTime?> verifiedAt = const Value.absent(),
                Value<DateTime?> expiresAt = const Value.absent(),
                Value<String?> verificationNotes = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => PartnerVerificationsCompanion(
                verificationId: verificationId,
                partnerId: partnerId,
                verificationType: verificationType,
                verificationStatus: verificationStatus,
                verificationData: verificationData,
                verifiedBy: verifiedBy,
                verifiedAt: verifiedAt,
                expiresAt: expiresAt,
                verificationNotes: verificationNotes,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> verificationId = const Value.absent(),
                required int partnerId,
                required String verificationType,
                required String verificationStatus,
                Value<String?> verificationData = const Value.absent(),
                Value<String?> verifiedBy = const Value.absent(),
                Value<DateTime?> verifiedAt = const Value.absent(),
                Value<DateTime?> expiresAt = const Value.absent(),
                Value<String?> verificationNotes = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => PartnerVerificationsCompanion.insert(
                verificationId: verificationId,
                partnerId: partnerId,
                verificationType: verificationType,
                verificationStatus: verificationStatus,
                verificationData: verificationData,
                verifiedBy: verifiedBy,
                verifiedAt: verifiedAt,
                expiresAt: expiresAt,
                verificationNotes: verificationNotes,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PartnerVerificationsTableProcessedTableManager =
    ProcessedTableManager<
      _$SafewordDatabase,
      $PartnerVerificationsTable,
      PartnerVerification,
      $$PartnerVerificationsTableFilterComposer,
      $$PartnerVerificationsTableOrderingComposer,
      $$PartnerVerificationsTableAnnotationComposer,
      $$PartnerVerificationsTableCreateCompanionBuilder,
      $$PartnerVerificationsTableUpdateCompanionBuilder,
      (
        PartnerVerification,
        BaseReferences<
          _$SafewordDatabase,
          $PartnerVerificationsTable,
          PartnerVerification
        >,
      ),
      PartnerVerification,
      PrefetchHooks Function()
    >;
typedef $$PartnerDevicesTableCreateCompanionBuilder =
    PartnerDevicesCompanion Function({
      Value<int> deviceId,
      required int partnerId,
      required String deviceType,
      required String deviceIdentifier,
      Value<String?> deviceName,
      Value<int> trustLevel,
      Value<DateTime?> lastSeen,
      Value<bool> isActive,
      Value<DateTime> createdAt,
      Value<int?> referenceRssi,
      Value<bool> proximityOptIn,
      Value<bool?> partnerOptInSeen,
      Value<String?> partnerOptInSeenAt,
      Value<String?> partnerPlatform,
    });
typedef $$PartnerDevicesTableUpdateCompanionBuilder =
    PartnerDevicesCompanion Function({
      Value<int> deviceId,
      Value<int> partnerId,
      Value<String> deviceType,
      Value<String> deviceIdentifier,
      Value<String?> deviceName,
      Value<int> trustLevel,
      Value<DateTime?> lastSeen,
      Value<bool> isActive,
      Value<DateTime> createdAt,
      Value<int?> referenceRssi,
      Value<bool> proximityOptIn,
      Value<bool?> partnerOptInSeen,
      Value<String?> partnerOptInSeenAt,
      Value<String?> partnerPlatform,
    });

class $$PartnerDevicesTableFilterComposer
    extends Composer<_$SafewordDatabase, $PartnerDevicesTable> {
  $$PartnerDevicesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get deviceId => $composableBuilder(
    column: $table.deviceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get partnerId => $composableBuilder(
    column: $table.partnerId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get deviceType => $composableBuilder(
    column: $table.deviceType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get deviceIdentifier => $composableBuilder(
    column: $table.deviceIdentifier,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get deviceName => $composableBuilder(
    column: $table.deviceName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get trustLevel => $composableBuilder(
    column: $table.trustLevel,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastSeen => $composableBuilder(
    column: $table.lastSeen,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isActive => $composableBuilder(
    column: $table.isActive,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get referenceRssi => $composableBuilder(
    column: $table.referenceRssi,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get proximityOptIn => $composableBuilder(
    column: $table.proximityOptIn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get partnerOptInSeen => $composableBuilder(
    column: $table.partnerOptInSeen,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get partnerOptInSeenAt => $composableBuilder(
    column: $table.partnerOptInSeenAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get partnerPlatform => $composableBuilder(
    column: $table.partnerPlatform,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PartnerDevicesTableOrderingComposer
    extends Composer<_$SafewordDatabase, $PartnerDevicesTable> {
  $$PartnerDevicesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get deviceId => $composableBuilder(
    column: $table.deviceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get partnerId => $composableBuilder(
    column: $table.partnerId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get deviceType => $composableBuilder(
    column: $table.deviceType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get deviceIdentifier => $composableBuilder(
    column: $table.deviceIdentifier,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get deviceName => $composableBuilder(
    column: $table.deviceName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get trustLevel => $composableBuilder(
    column: $table.trustLevel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastSeen => $composableBuilder(
    column: $table.lastSeen,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isActive => $composableBuilder(
    column: $table.isActive,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get referenceRssi => $composableBuilder(
    column: $table.referenceRssi,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get proximityOptIn => $composableBuilder(
    column: $table.proximityOptIn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get partnerOptInSeen => $composableBuilder(
    column: $table.partnerOptInSeen,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get partnerOptInSeenAt => $composableBuilder(
    column: $table.partnerOptInSeenAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get partnerPlatform => $composableBuilder(
    column: $table.partnerPlatform,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PartnerDevicesTableAnnotationComposer
    extends Composer<_$SafewordDatabase, $PartnerDevicesTable> {
  $$PartnerDevicesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get deviceId =>
      $composableBuilder(column: $table.deviceId, builder: (column) => column);

  GeneratedColumn<int> get partnerId =>
      $composableBuilder(column: $table.partnerId, builder: (column) => column);

  GeneratedColumn<String> get deviceType => $composableBuilder(
    column: $table.deviceType,
    builder: (column) => column,
  );

  GeneratedColumn<String> get deviceIdentifier => $composableBuilder(
    column: $table.deviceIdentifier,
    builder: (column) => column,
  );

  GeneratedColumn<String> get deviceName => $composableBuilder(
    column: $table.deviceName,
    builder: (column) => column,
  );

  GeneratedColumn<int> get trustLevel => $composableBuilder(
    column: $table.trustLevel,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get lastSeen =>
      $composableBuilder(column: $table.lastSeen, builder: (column) => column);

  GeneratedColumn<bool> get isActive =>
      $composableBuilder(column: $table.isActive, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get referenceRssi => $composableBuilder(
    column: $table.referenceRssi,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get proximityOptIn => $composableBuilder(
    column: $table.proximityOptIn,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get partnerOptInSeen => $composableBuilder(
    column: $table.partnerOptInSeen,
    builder: (column) => column,
  );

  GeneratedColumn<String> get partnerOptInSeenAt => $composableBuilder(
    column: $table.partnerOptInSeenAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get partnerPlatform => $composableBuilder(
    column: $table.partnerPlatform,
    builder: (column) => column,
  );
}

class $$PartnerDevicesTableTableManager
    extends
        RootTableManager<
          _$SafewordDatabase,
          $PartnerDevicesTable,
          PartnerDevice,
          $$PartnerDevicesTableFilterComposer,
          $$PartnerDevicesTableOrderingComposer,
          $$PartnerDevicesTableAnnotationComposer,
          $$PartnerDevicesTableCreateCompanionBuilder,
          $$PartnerDevicesTableUpdateCompanionBuilder,
          (
            PartnerDevice,
            BaseReferences<
              _$SafewordDatabase,
              $PartnerDevicesTable,
              PartnerDevice
            >,
          ),
          PartnerDevice,
          PrefetchHooks Function()
        > {
  $$PartnerDevicesTableTableManager(
    _$SafewordDatabase db,
    $PartnerDevicesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PartnerDevicesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PartnerDevicesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PartnerDevicesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> deviceId = const Value.absent(),
                Value<int> partnerId = const Value.absent(),
                Value<String> deviceType = const Value.absent(),
                Value<String> deviceIdentifier = const Value.absent(),
                Value<String?> deviceName = const Value.absent(),
                Value<int> trustLevel = const Value.absent(),
                Value<DateTime?> lastSeen = const Value.absent(),
                Value<bool> isActive = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int?> referenceRssi = const Value.absent(),
                Value<bool> proximityOptIn = const Value.absent(),
                Value<bool?> partnerOptInSeen = const Value.absent(),
                Value<String?> partnerOptInSeenAt = const Value.absent(),
                Value<String?> partnerPlatform = const Value.absent(),
              }) => PartnerDevicesCompanion(
                deviceId: deviceId,
                partnerId: partnerId,
                deviceType: deviceType,
                deviceIdentifier: deviceIdentifier,
                deviceName: deviceName,
                trustLevel: trustLevel,
                lastSeen: lastSeen,
                isActive: isActive,
                createdAt: createdAt,
                referenceRssi: referenceRssi,
                proximityOptIn: proximityOptIn,
                partnerOptInSeen: partnerOptInSeen,
                partnerOptInSeenAt: partnerOptInSeenAt,
                partnerPlatform: partnerPlatform,
              ),
          createCompanionCallback:
              ({
                Value<int> deviceId = const Value.absent(),
                required int partnerId,
                required String deviceType,
                required String deviceIdentifier,
                Value<String?> deviceName = const Value.absent(),
                Value<int> trustLevel = const Value.absent(),
                Value<DateTime?> lastSeen = const Value.absent(),
                Value<bool> isActive = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int?> referenceRssi = const Value.absent(),
                Value<bool> proximityOptIn = const Value.absent(),
                Value<bool?> partnerOptInSeen = const Value.absent(),
                Value<String?> partnerOptInSeenAt = const Value.absent(),
                Value<String?> partnerPlatform = const Value.absent(),
              }) => PartnerDevicesCompanion.insert(
                deviceId: deviceId,
                partnerId: partnerId,
                deviceType: deviceType,
                deviceIdentifier: deviceIdentifier,
                deviceName: deviceName,
                trustLevel: trustLevel,
                lastSeen: lastSeen,
                isActive: isActive,
                createdAt: createdAt,
                referenceRssi: referenceRssi,
                proximityOptIn: proximityOptIn,
                partnerOptInSeen: partnerOptInSeen,
                partnerOptInSeenAt: partnerOptInSeenAt,
                partnerPlatform: partnerPlatform,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PartnerDevicesTableProcessedTableManager =
    ProcessedTableManager<
      _$SafewordDatabase,
      $PartnerDevicesTable,
      PartnerDevice,
      $$PartnerDevicesTableFilterComposer,
      $$PartnerDevicesTableOrderingComposer,
      $$PartnerDevicesTableAnnotationComposer,
      $$PartnerDevicesTableCreateCompanionBuilder,
      $$PartnerDevicesTableUpdateCompanionBuilder,
      (
        PartnerDevice,
        BaseReferences<_$SafewordDatabase, $PartnerDevicesTable, PartnerDevice>,
      ),
      PartnerDevice,
      PrefetchHooks Function()
    >;
typedef $$PartnerRelationshipsTableCreateCompanionBuilder =
    PartnerRelationshipsCompanion Function({
      required String relationshipId,
      required String userId,
      required String partnerIdentifier,
      Value<String?> relationshipName,
      Value<String?> retentionOverride,
      Value<DateTime> createdAt,
      Value<bool> isActive,
      Value<int> rowid,
    });
typedef $$PartnerRelationshipsTableUpdateCompanionBuilder =
    PartnerRelationshipsCompanion Function({
      Value<String> relationshipId,
      Value<String> userId,
      Value<String> partnerIdentifier,
      Value<String?> relationshipName,
      Value<String?> retentionOverride,
      Value<DateTime> createdAt,
      Value<bool> isActive,
      Value<int> rowid,
    });

class $$PartnerRelationshipsTableFilterComposer
    extends Composer<_$SafewordDatabase, $PartnerRelationshipsTable> {
  $$PartnerRelationshipsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get relationshipId => $composableBuilder(
    column: $table.relationshipId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get partnerIdentifier => $composableBuilder(
    column: $table.partnerIdentifier,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get relationshipName => $composableBuilder(
    column: $table.relationshipName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get retentionOverride => $composableBuilder(
    column: $table.retentionOverride,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isActive => $composableBuilder(
    column: $table.isActive,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PartnerRelationshipsTableOrderingComposer
    extends Composer<_$SafewordDatabase, $PartnerRelationshipsTable> {
  $$PartnerRelationshipsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get relationshipId => $composableBuilder(
    column: $table.relationshipId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get partnerIdentifier => $composableBuilder(
    column: $table.partnerIdentifier,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get relationshipName => $composableBuilder(
    column: $table.relationshipName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get retentionOverride => $composableBuilder(
    column: $table.retentionOverride,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isActive => $composableBuilder(
    column: $table.isActive,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PartnerRelationshipsTableAnnotationComposer
    extends Composer<_$SafewordDatabase, $PartnerRelationshipsTable> {
  $$PartnerRelationshipsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get relationshipId => $composableBuilder(
    column: $table.relationshipId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<String> get partnerIdentifier => $composableBuilder(
    column: $table.partnerIdentifier,
    builder: (column) => column,
  );

  GeneratedColumn<String> get relationshipName => $composableBuilder(
    column: $table.relationshipName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get retentionOverride => $composableBuilder(
    column: $table.retentionOverride,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<bool> get isActive =>
      $composableBuilder(column: $table.isActive, builder: (column) => column);
}

class $$PartnerRelationshipsTableTableManager
    extends
        RootTableManager<
          _$SafewordDatabase,
          $PartnerRelationshipsTable,
          PartnerRelationship,
          $$PartnerRelationshipsTableFilterComposer,
          $$PartnerRelationshipsTableOrderingComposer,
          $$PartnerRelationshipsTableAnnotationComposer,
          $$PartnerRelationshipsTableCreateCompanionBuilder,
          $$PartnerRelationshipsTableUpdateCompanionBuilder,
          (
            PartnerRelationship,
            BaseReferences<
              _$SafewordDatabase,
              $PartnerRelationshipsTable,
              PartnerRelationship
            >,
          ),
          PartnerRelationship,
          PrefetchHooks Function()
        > {
  $$PartnerRelationshipsTableTableManager(
    _$SafewordDatabase db,
    $PartnerRelationshipsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PartnerRelationshipsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PartnerRelationshipsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$PartnerRelationshipsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> relationshipId = const Value.absent(),
                Value<String> userId = const Value.absent(),
                Value<String> partnerIdentifier = const Value.absent(),
                Value<String?> relationshipName = const Value.absent(),
                Value<String?> retentionOverride = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<bool> isActive = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PartnerRelationshipsCompanion(
                relationshipId: relationshipId,
                userId: userId,
                partnerIdentifier: partnerIdentifier,
                relationshipName: relationshipName,
                retentionOverride: retentionOverride,
                createdAt: createdAt,
                isActive: isActive,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String relationshipId,
                required String userId,
                required String partnerIdentifier,
                Value<String?> relationshipName = const Value.absent(),
                Value<String?> retentionOverride = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<bool> isActive = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PartnerRelationshipsCompanion.insert(
                relationshipId: relationshipId,
                userId: userId,
                partnerIdentifier: partnerIdentifier,
                relationshipName: relationshipName,
                retentionOverride: retentionOverride,
                createdAt: createdAt,
                isActive: isActive,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PartnerRelationshipsTableProcessedTableManager =
    ProcessedTableManager<
      _$SafewordDatabase,
      $PartnerRelationshipsTable,
      PartnerRelationship,
      $$PartnerRelationshipsTableFilterComposer,
      $$PartnerRelationshipsTableOrderingComposer,
      $$PartnerRelationshipsTableAnnotationComposer,
      $$PartnerRelationshipsTableCreateCompanionBuilder,
      $$PartnerRelationshipsTableUpdateCompanionBuilder,
      (
        PartnerRelationship,
        BaseReferences<
          _$SafewordDatabase,
          $PartnerRelationshipsTable,
          PartnerRelationship
        >,
      ),
      PartnerRelationship,
      PrefetchHooks Function()
    >;
typedef $$SessionFollowupDataTableTableCreateCompanionBuilder =
    SessionFollowupDataTableCompanion Function({
      required String followupId,
      required String sessionId,
      Value<String?> afternoonAfterData,
      Value<String?> severityData,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });
typedef $$SessionFollowupDataTableTableUpdateCompanionBuilder =
    SessionFollowupDataTableCompanion Function({
      Value<String> followupId,
      Value<String> sessionId,
      Value<String?> afternoonAfterData,
      Value<String?> severityData,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });

class $$SessionFollowupDataTableTableFilterComposer
    extends Composer<_$SafewordDatabase, $SessionFollowupDataTableTable> {
  $$SessionFollowupDataTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get followupId => $composableBuilder(
    column: $table.followupId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sessionId => $composableBuilder(
    column: $table.sessionId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get afternoonAfterData => $composableBuilder(
    column: $table.afternoonAfterData,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get severityData => $composableBuilder(
    column: $table.severityData,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SessionFollowupDataTableTableOrderingComposer
    extends Composer<_$SafewordDatabase, $SessionFollowupDataTableTable> {
  $$SessionFollowupDataTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get followupId => $composableBuilder(
    column: $table.followupId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sessionId => $composableBuilder(
    column: $table.sessionId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get afternoonAfterData => $composableBuilder(
    column: $table.afternoonAfterData,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get severityData => $composableBuilder(
    column: $table.severityData,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SessionFollowupDataTableTableAnnotationComposer
    extends Composer<_$SafewordDatabase, $SessionFollowupDataTableTable> {
  $$SessionFollowupDataTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get followupId => $composableBuilder(
    column: $table.followupId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get sessionId =>
      $composableBuilder(column: $table.sessionId, builder: (column) => column);

  GeneratedColumn<String> get afternoonAfterData => $composableBuilder(
    column: $table.afternoonAfterData,
    builder: (column) => column,
  );

  GeneratedColumn<String> get severityData => $composableBuilder(
    column: $table.severityData,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$SessionFollowupDataTableTableTableManager
    extends
        RootTableManager<
          _$SafewordDatabase,
          $SessionFollowupDataTableTable,
          SessionFollowupData,
          $$SessionFollowupDataTableTableFilterComposer,
          $$SessionFollowupDataTableTableOrderingComposer,
          $$SessionFollowupDataTableTableAnnotationComposer,
          $$SessionFollowupDataTableTableCreateCompanionBuilder,
          $$SessionFollowupDataTableTableUpdateCompanionBuilder,
          (
            SessionFollowupData,
            BaseReferences<
              _$SafewordDatabase,
              $SessionFollowupDataTableTable,
              SessionFollowupData
            >,
          ),
          SessionFollowupData,
          PrefetchHooks Function()
        > {
  $$SessionFollowupDataTableTableTableManager(
    _$SafewordDatabase db,
    $SessionFollowupDataTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SessionFollowupDataTableTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$SessionFollowupDataTableTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$SessionFollowupDataTableTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> followupId = const Value.absent(),
                Value<String> sessionId = const Value.absent(),
                Value<String?> afternoonAfterData = const Value.absent(),
                Value<String?> severityData = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SessionFollowupDataTableCompanion(
                followupId: followupId,
                sessionId: sessionId,
                afternoonAfterData: afternoonAfterData,
                severityData: severityData,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String followupId,
                required String sessionId,
                Value<String?> afternoonAfterData = const Value.absent(),
                Value<String?> severityData = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SessionFollowupDataTableCompanion.insert(
                followupId: followupId,
                sessionId: sessionId,
                afternoonAfterData: afternoonAfterData,
                severityData: severityData,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SessionFollowupDataTableTableProcessedTableManager =
    ProcessedTableManager<
      _$SafewordDatabase,
      $SessionFollowupDataTableTable,
      SessionFollowupData,
      $$SessionFollowupDataTableTableFilterComposer,
      $$SessionFollowupDataTableTableOrderingComposer,
      $$SessionFollowupDataTableTableAnnotationComposer,
      $$SessionFollowupDataTableTableCreateCompanionBuilder,
      $$SessionFollowupDataTableTableUpdateCompanionBuilder,
      (
        SessionFollowupData,
        BaseReferences<
          _$SafewordDatabase,
          $SessionFollowupDataTableTable,
          SessionFollowupData
        >,
      ),
      SessionFollowupData,
      PrefetchHooks Function()
    >;
typedef $$UserRetentionPreferencesTableCreateCompanionBuilder =
    UserRetentionPreferencesCompanion Function({
      required String userId,
      Value<String> globalRetentionPolicy,
      Value<String> sessionMetadataRetention,
      Value<String> safewordEventsRetention,
      Value<String> audioRecordingsRetention,
      Value<String> followupDataRetention,
      Value<String> analyticsDataRetention,
      Value<String?> privacyAcknowledgments,
      Value<DateTime> lastUpdated,
      Value<int> rowid,
    });
typedef $$UserRetentionPreferencesTableUpdateCompanionBuilder =
    UserRetentionPreferencesCompanion Function({
      Value<String> userId,
      Value<String> globalRetentionPolicy,
      Value<String> sessionMetadataRetention,
      Value<String> safewordEventsRetention,
      Value<String> audioRecordingsRetention,
      Value<String> followupDataRetention,
      Value<String> analyticsDataRetention,
      Value<String?> privacyAcknowledgments,
      Value<DateTime> lastUpdated,
      Value<int> rowid,
    });

class $$UserRetentionPreferencesTableFilterComposer
    extends Composer<_$SafewordDatabase, $UserRetentionPreferencesTable> {
  $$UserRetentionPreferencesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get globalRetentionPolicy => $composableBuilder(
    column: $table.globalRetentionPolicy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sessionMetadataRetention => $composableBuilder(
    column: $table.sessionMetadataRetention,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get safewordEventsRetention => $composableBuilder(
    column: $table.safewordEventsRetention,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get audioRecordingsRetention => $composableBuilder(
    column: $table.audioRecordingsRetention,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get followupDataRetention => $composableBuilder(
    column: $table.followupDataRetention,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get analyticsDataRetention => $composableBuilder(
    column: $table.analyticsDataRetention,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get privacyAcknowledgments => $composableBuilder(
    column: $table.privacyAcknowledgments,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastUpdated => $composableBuilder(
    column: $table.lastUpdated,
    builder: (column) => ColumnFilters(column),
  );
}

class $$UserRetentionPreferencesTableOrderingComposer
    extends Composer<_$SafewordDatabase, $UserRetentionPreferencesTable> {
  $$UserRetentionPreferencesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get globalRetentionPolicy => $composableBuilder(
    column: $table.globalRetentionPolicy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sessionMetadataRetention => $composableBuilder(
    column: $table.sessionMetadataRetention,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get safewordEventsRetention => $composableBuilder(
    column: $table.safewordEventsRetention,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get audioRecordingsRetention => $composableBuilder(
    column: $table.audioRecordingsRetention,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get followupDataRetention => $composableBuilder(
    column: $table.followupDataRetention,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get analyticsDataRetention => $composableBuilder(
    column: $table.analyticsDataRetention,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get privacyAcknowledgments => $composableBuilder(
    column: $table.privacyAcknowledgments,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastUpdated => $composableBuilder(
    column: $table.lastUpdated,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$UserRetentionPreferencesTableAnnotationComposer
    extends Composer<_$SafewordDatabase, $UserRetentionPreferencesTable> {
  $$UserRetentionPreferencesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<String> get globalRetentionPolicy => $composableBuilder(
    column: $table.globalRetentionPolicy,
    builder: (column) => column,
  );

  GeneratedColumn<String> get sessionMetadataRetention => $composableBuilder(
    column: $table.sessionMetadataRetention,
    builder: (column) => column,
  );

  GeneratedColumn<String> get safewordEventsRetention => $composableBuilder(
    column: $table.safewordEventsRetention,
    builder: (column) => column,
  );

  GeneratedColumn<String> get audioRecordingsRetention => $composableBuilder(
    column: $table.audioRecordingsRetention,
    builder: (column) => column,
  );

  GeneratedColumn<String> get followupDataRetention => $composableBuilder(
    column: $table.followupDataRetention,
    builder: (column) => column,
  );

  GeneratedColumn<String> get analyticsDataRetention => $composableBuilder(
    column: $table.analyticsDataRetention,
    builder: (column) => column,
  );

  GeneratedColumn<String> get privacyAcknowledgments => $composableBuilder(
    column: $table.privacyAcknowledgments,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get lastUpdated => $composableBuilder(
    column: $table.lastUpdated,
    builder: (column) => column,
  );
}

class $$UserRetentionPreferencesTableTableManager
    extends
        RootTableManager<
          _$SafewordDatabase,
          $UserRetentionPreferencesTable,
          UserRetentionPreference,
          $$UserRetentionPreferencesTableFilterComposer,
          $$UserRetentionPreferencesTableOrderingComposer,
          $$UserRetentionPreferencesTableAnnotationComposer,
          $$UserRetentionPreferencesTableCreateCompanionBuilder,
          $$UserRetentionPreferencesTableUpdateCompanionBuilder,
          (
            UserRetentionPreference,
            BaseReferences<
              _$SafewordDatabase,
              $UserRetentionPreferencesTable,
              UserRetentionPreference
            >,
          ),
          UserRetentionPreference,
          PrefetchHooks Function()
        > {
  $$UserRetentionPreferencesTableTableManager(
    _$SafewordDatabase db,
    $UserRetentionPreferencesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$UserRetentionPreferencesTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$UserRetentionPreferencesTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$UserRetentionPreferencesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> userId = const Value.absent(),
                Value<String> globalRetentionPolicy = const Value.absent(),
                Value<String> sessionMetadataRetention = const Value.absent(),
                Value<String> safewordEventsRetention = const Value.absent(),
                Value<String> audioRecordingsRetention = const Value.absent(),
                Value<String> followupDataRetention = const Value.absent(),
                Value<String> analyticsDataRetention = const Value.absent(),
                Value<String?> privacyAcknowledgments = const Value.absent(),
                Value<DateTime> lastUpdated = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => UserRetentionPreferencesCompanion(
                userId: userId,
                globalRetentionPolicy: globalRetentionPolicy,
                sessionMetadataRetention: sessionMetadataRetention,
                safewordEventsRetention: safewordEventsRetention,
                audioRecordingsRetention: audioRecordingsRetention,
                followupDataRetention: followupDataRetention,
                analyticsDataRetention: analyticsDataRetention,
                privacyAcknowledgments: privacyAcknowledgments,
                lastUpdated: lastUpdated,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String userId,
                Value<String> globalRetentionPolicy = const Value.absent(),
                Value<String> sessionMetadataRetention = const Value.absent(),
                Value<String> safewordEventsRetention = const Value.absent(),
                Value<String> audioRecordingsRetention = const Value.absent(),
                Value<String> followupDataRetention = const Value.absent(),
                Value<String> analyticsDataRetention = const Value.absent(),
                Value<String?> privacyAcknowledgments = const Value.absent(),
                Value<DateTime> lastUpdated = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => UserRetentionPreferencesCompanion.insert(
                userId: userId,
                globalRetentionPolicy: globalRetentionPolicy,
                sessionMetadataRetention: sessionMetadataRetention,
                safewordEventsRetention: safewordEventsRetention,
                audioRecordingsRetention: audioRecordingsRetention,
                followupDataRetention: followupDataRetention,
                analyticsDataRetention: analyticsDataRetention,
                privacyAcknowledgments: privacyAcknowledgments,
                lastUpdated: lastUpdated,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$UserRetentionPreferencesTableProcessedTableManager =
    ProcessedTableManager<
      _$SafewordDatabase,
      $UserRetentionPreferencesTable,
      UserRetentionPreference,
      $$UserRetentionPreferencesTableFilterComposer,
      $$UserRetentionPreferencesTableOrderingComposer,
      $$UserRetentionPreferencesTableAnnotationComposer,
      $$UserRetentionPreferencesTableCreateCompanionBuilder,
      $$UserRetentionPreferencesTableUpdateCompanionBuilder,
      (
        UserRetentionPreference,
        BaseReferences<
          _$SafewordDatabase,
          $UserRetentionPreferencesTable,
          UserRetentionPreference
        >,
      ),
      UserRetentionPreference,
      PrefetchHooks Function()
    >;
typedef $$PartnerConsentConfigsTableCreateCompanionBuilder =
    PartnerConsentConfigsCompanion Function({
      Value<int> configId,
      required String userId,
      required int partnerId,
      required String topicId,
      required String configData,
      Value<String?> configSummary,
      Value<DateTime?> completedAt,
      Value<int> scoreContribution,
      Value<int> version,
      Value<String> topicVersion,
      Value<int?> refreshIntervalDays,
      Value<bool> isRequired,
      Value<int> displayOrder,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
    });
typedef $$PartnerConsentConfigsTableUpdateCompanionBuilder =
    PartnerConsentConfigsCompanion Function({
      Value<int> configId,
      Value<String> userId,
      Value<int> partnerId,
      Value<String> topicId,
      Value<String> configData,
      Value<String?> configSummary,
      Value<DateTime?> completedAt,
      Value<int> scoreContribution,
      Value<int> version,
      Value<String> topicVersion,
      Value<int?> refreshIntervalDays,
      Value<bool> isRequired,
      Value<int> displayOrder,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
    });

class $$PartnerConsentConfigsTableFilterComposer
    extends Composer<_$SafewordDatabase, $PartnerConsentConfigsTable> {
  $$PartnerConsentConfigsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get configId => $composableBuilder(
    column: $table.configId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get partnerId => $composableBuilder(
    column: $table.partnerId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get topicId => $composableBuilder(
    column: $table.topicId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get configData => $composableBuilder(
    column: $table.configData,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get configSummary => $composableBuilder(
    column: $table.configSummary,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get scoreContribution => $composableBuilder(
    column: $table.scoreContribution,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get topicVersion => $composableBuilder(
    column: $table.topicVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get refreshIntervalDays => $composableBuilder(
    column: $table.refreshIntervalDays,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isRequired => $composableBuilder(
    column: $table.isRequired,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get displayOrder => $composableBuilder(
    column: $table.displayOrder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PartnerConsentConfigsTableOrderingComposer
    extends Composer<_$SafewordDatabase, $PartnerConsentConfigsTable> {
  $$PartnerConsentConfigsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get configId => $composableBuilder(
    column: $table.configId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get partnerId => $composableBuilder(
    column: $table.partnerId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get topicId => $composableBuilder(
    column: $table.topicId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get configData => $composableBuilder(
    column: $table.configData,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get configSummary => $composableBuilder(
    column: $table.configSummary,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get scoreContribution => $composableBuilder(
    column: $table.scoreContribution,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get topicVersion => $composableBuilder(
    column: $table.topicVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get refreshIntervalDays => $composableBuilder(
    column: $table.refreshIntervalDays,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isRequired => $composableBuilder(
    column: $table.isRequired,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get displayOrder => $composableBuilder(
    column: $table.displayOrder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PartnerConsentConfigsTableAnnotationComposer
    extends Composer<_$SafewordDatabase, $PartnerConsentConfigsTable> {
  $$PartnerConsentConfigsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get configId =>
      $composableBuilder(column: $table.configId, builder: (column) => column);

  GeneratedColumn<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<int> get partnerId =>
      $composableBuilder(column: $table.partnerId, builder: (column) => column);

  GeneratedColumn<String> get topicId =>
      $composableBuilder(column: $table.topicId, builder: (column) => column);

  GeneratedColumn<String> get configData => $composableBuilder(
    column: $table.configData,
    builder: (column) => column,
  );

  GeneratedColumn<String> get configSummary => $composableBuilder(
    column: $table.configSummary,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get scoreContribution => $composableBuilder(
    column: $table.scoreContribution,
    builder: (column) => column,
  );

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<String> get topicVersion => $composableBuilder(
    column: $table.topicVersion,
    builder: (column) => column,
  );

  GeneratedColumn<int> get refreshIntervalDays => $composableBuilder(
    column: $table.refreshIntervalDays,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isRequired => $composableBuilder(
    column: $table.isRequired,
    builder: (column) => column,
  );

  GeneratedColumn<int> get displayOrder => $composableBuilder(
    column: $table.displayOrder,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$PartnerConsentConfigsTableTableManager
    extends
        RootTableManager<
          _$SafewordDatabase,
          $PartnerConsentConfigsTable,
          PartnerConsentConfig,
          $$PartnerConsentConfigsTableFilterComposer,
          $$PartnerConsentConfigsTableOrderingComposer,
          $$PartnerConsentConfigsTableAnnotationComposer,
          $$PartnerConsentConfigsTableCreateCompanionBuilder,
          $$PartnerConsentConfigsTableUpdateCompanionBuilder,
          (
            PartnerConsentConfig,
            BaseReferences<
              _$SafewordDatabase,
              $PartnerConsentConfigsTable,
              PartnerConsentConfig
            >,
          ),
          PartnerConsentConfig,
          PrefetchHooks Function()
        > {
  $$PartnerConsentConfigsTableTableManager(
    _$SafewordDatabase db,
    $PartnerConsentConfigsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PartnerConsentConfigsTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$PartnerConsentConfigsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$PartnerConsentConfigsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> configId = const Value.absent(),
                Value<String> userId = const Value.absent(),
                Value<int> partnerId = const Value.absent(),
                Value<String> topicId = const Value.absent(),
                Value<String> configData = const Value.absent(),
                Value<String?> configSummary = const Value.absent(),
                Value<DateTime?> completedAt = const Value.absent(),
                Value<int> scoreContribution = const Value.absent(),
                Value<int> version = const Value.absent(),
                Value<String> topicVersion = const Value.absent(),
                Value<int?> refreshIntervalDays = const Value.absent(),
                Value<bool> isRequired = const Value.absent(),
                Value<int> displayOrder = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => PartnerConsentConfigsCompanion(
                configId: configId,
                userId: userId,
                partnerId: partnerId,
                topicId: topicId,
                configData: configData,
                configSummary: configSummary,
                completedAt: completedAt,
                scoreContribution: scoreContribution,
                version: version,
                topicVersion: topicVersion,
                refreshIntervalDays: refreshIntervalDays,
                isRequired: isRequired,
                displayOrder: displayOrder,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> configId = const Value.absent(),
                required String userId,
                required int partnerId,
                required String topicId,
                required String configData,
                Value<String?> configSummary = const Value.absent(),
                Value<DateTime?> completedAt = const Value.absent(),
                Value<int> scoreContribution = const Value.absent(),
                Value<int> version = const Value.absent(),
                Value<String> topicVersion = const Value.absent(),
                Value<int?> refreshIntervalDays = const Value.absent(),
                Value<bool> isRequired = const Value.absent(),
                Value<int> displayOrder = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => PartnerConsentConfigsCompanion.insert(
                configId: configId,
                userId: userId,
                partnerId: partnerId,
                topicId: topicId,
                configData: configData,
                configSummary: configSummary,
                completedAt: completedAt,
                scoreContribution: scoreContribution,
                version: version,
                topicVersion: topicVersion,
                refreshIntervalDays: refreshIntervalDays,
                isRequired: isRequired,
                displayOrder: displayOrder,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PartnerConsentConfigsTableProcessedTableManager =
    ProcessedTableManager<
      _$SafewordDatabase,
      $PartnerConsentConfigsTable,
      PartnerConsentConfig,
      $$PartnerConsentConfigsTableFilterComposer,
      $$PartnerConsentConfigsTableOrderingComposer,
      $$PartnerConsentConfigsTableAnnotationComposer,
      $$PartnerConsentConfigsTableCreateCompanionBuilder,
      $$PartnerConsentConfigsTableUpdateCompanionBuilder,
      (
        PartnerConsentConfig,
        BaseReferences<
          _$SafewordDatabase,
          $PartnerConsentConfigsTable,
          PartnerConsentConfig
        >,
      ),
      PartnerConsentConfig,
      PrefetchHooks Function()
    >;
typedef $$ConsentTopicRegistriesTableCreateCompanionBuilder =
    ConsentTopicRegistriesCompanion Function({
      required String topicId,
      required String displayName,
      Value<String?> description,
      Value<String?> iconName,
      required String topicType,
      required int defaultDisplayOrder,
      Value<String> schemaVersion,
      Value<String?> minAppVersion,
      Value<int> maxScoreContribution,
      Value<int?> refreshIntervalDays,
      Value<bool> isEnabled,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });
typedef $$ConsentTopicRegistriesTableUpdateCompanionBuilder =
    ConsentTopicRegistriesCompanion Function({
      Value<String> topicId,
      Value<String> displayName,
      Value<String?> description,
      Value<String?> iconName,
      Value<String> topicType,
      Value<int> defaultDisplayOrder,
      Value<String> schemaVersion,
      Value<String?> minAppVersion,
      Value<int> maxScoreContribution,
      Value<int?> refreshIntervalDays,
      Value<bool> isEnabled,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

class $$ConsentTopicRegistriesTableFilterComposer
    extends Composer<_$SafewordDatabase, $ConsentTopicRegistriesTable> {
  $$ConsentTopicRegistriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get topicId => $composableBuilder(
    column: $table.topicId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get iconName => $composableBuilder(
    column: $table.iconName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get topicType => $composableBuilder(
    column: $table.topicType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get defaultDisplayOrder => $composableBuilder(
    column: $table.defaultDisplayOrder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get schemaVersion => $composableBuilder(
    column: $table.schemaVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get minAppVersion => $composableBuilder(
    column: $table.minAppVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get maxScoreContribution => $composableBuilder(
    column: $table.maxScoreContribution,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get refreshIntervalDays => $composableBuilder(
    column: $table.refreshIntervalDays,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isEnabled => $composableBuilder(
    column: $table.isEnabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ConsentTopicRegistriesTableOrderingComposer
    extends Composer<_$SafewordDatabase, $ConsentTopicRegistriesTable> {
  $$ConsentTopicRegistriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get topicId => $composableBuilder(
    column: $table.topicId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get iconName => $composableBuilder(
    column: $table.iconName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get topicType => $composableBuilder(
    column: $table.topicType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get defaultDisplayOrder => $composableBuilder(
    column: $table.defaultDisplayOrder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get schemaVersion => $composableBuilder(
    column: $table.schemaVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get minAppVersion => $composableBuilder(
    column: $table.minAppVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get maxScoreContribution => $composableBuilder(
    column: $table.maxScoreContribution,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get refreshIntervalDays => $composableBuilder(
    column: $table.refreshIntervalDays,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isEnabled => $composableBuilder(
    column: $table.isEnabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ConsentTopicRegistriesTableAnnotationComposer
    extends Composer<_$SafewordDatabase, $ConsentTopicRegistriesTable> {
  $$ConsentTopicRegistriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get topicId =>
      $composableBuilder(column: $table.topicId, builder: (column) => column);

  GeneratedColumn<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumn<String> get iconName =>
      $composableBuilder(column: $table.iconName, builder: (column) => column);

  GeneratedColumn<String> get topicType =>
      $composableBuilder(column: $table.topicType, builder: (column) => column);

  GeneratedColumn<int> get defaultDisplayOrder => $composableBuilder(
    column: $table.defaultDisplayOrder,
    builder: (column) => column,
  );

  GeneratedColumn<String> get schemaVersion => $composableBuilder(
    column: $table.schemaVersion,
    builder: (column) => column,
  );

  GeneratedColumn<String> get minAppVersion => $composableBuilder(
    column: $table.minAppVersion,
    builder: (column) => column,
  );

  GeneratedColumn<int> get maxScoreContribution => $composableBuilder(
    column: $table.maxScoreContribution,
    builder: (column) => column,
  );

  GeneratedColumn<int> get refreshIntervalDays => $composableBuilder(
    column: $table.refreshIntervalDays,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isEnabled =>
      $composableBuilder(column: $table.isEnabled, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$ConsentTopicRegistriesTableTableManager
    extends
        RootTableManager<
          _$SafewordDatabase,
          $ConsentTopicRegistriesTable,
          ConsentTopicRegistry,
          $$ConsentTopicRegistriesTableFilterComposer,
          $$ConsentTopicRegistriesTableOrderingComposer,
          $$ConsentTopicRegistriesTableAnnotationComposer,
          $$ConsentTopicRegistriesTableCreateCompanionBuilder,
          $$ConsentTopicRegistriesTableUpdateCompanionBuilder,
          (
            ConsentTopicRegistry,
            BaseReferences<
              _$SafewordDatabase,
              $ConsentTopicRegistriesTable,
              ConsentTopicRegistry
            >,
          ),
          ConsentTopicRegistry,
          PrefetchHooks Function()
        > {
  $$ConsentTopicRegistriesTableTableManager(
    _$SafewordDatabase db,
    $ConsentTopicRegistriesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ConsentTopicRegistriesTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$ConsentTopicRegistriesTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$ConsentTopicRegistriesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> topicId = const Value.absent(),
                Value<String> displayName = const Value.absent(),
                Value<String?> description = const Value.absent(),
                Value<String?> iconName = const Value.absent(),
                Value<String> topicType = const Value.absent(),
                Value<int> defaultDisplayOrder = const Value.absent(),
                Value<String> schemaVersion = const Value.absent(),
                Value<String?> minAppVersion = const Value.absent(),
                Value<int> maxScoreContribution = const Value.absent(),
                Value<int?> refreshIntervalDays = const Value.absent(),
                Value<bool> isEnabled = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ConsentTopicRegistriesCompanion(
                topicId: topicId,
                displayName: displayName,
                description: description,
                iconName: iconName,
                topicType: topicType,
                defaultDisplayOrder: defaultDisplayOrder,
                schemaVersion: schemaVersion,
                minAppVersion: minAppVersion,
                maxScoreContribution: maxScoreContribution,
                refreshIntervalDays: refreshIntervalDays,
                isEnabled: isEnabled,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String topicId,
                required String displayName,
                Value<String?> description = const Value.absent(),
                Value<String?> iconName = const Value.absent(),
                required String topicType,
                required int defaultDisplayOrder,
                Value<String> schemaVersion = const Value.absent(),
                Value<String?> minAppVersion = const Value.absent(),
                Value<int> maxScoreContribution = const Value.absent(),
                Value<int?> refreshIntervalDays = const Value.absent(),
                Value<bool> isEnabled = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ConsentTopicRegistriesCompanion.insert(
                topicId: topicId,
                displayName: displayName,
                description: description,
                iconName: iconName,
                topicType: topicType,
                defaultDisplayOrder: defaultDisplayOrder,
                schemaVersion: schemaVersion,
                minAppVersion: minAppVersion,
                maxScoreContribution: maxScoreContribution,
                refreshIntervalDays: refreshIntervalDays,
                isEnabled: isEnabled,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ConsentTopicRegistriesTableProcessedTableManager =
    ProcessedTableManager<
      _$SafewordDatabase,
      $ConsentTopicRegistriesTable,
      ConsentTopicRegistry,
      $$ConsentTopicRegistriesTableFilterComposer,
      $$ConsentTopicRegistriesTableOrderingComposer,
      $$ConsentTopicRegistriesTableAnnotationComposer,
      $$ConsentTopicRegistriesTableCreateCompanionBuilder,
      $$ConsentTopicRegistriesTableUpdateCompanionBuilder,
      (
        ConsentTopicRegistry,
        BaseReferences<
          _$SafewordDatabase,
          $ConsentTopicRegistriesTable,
          ConsentTopicRegistry
        >,
      ),
      ConsentTopicRegistry,
      PrefetchHooks Function()
    >;
typedef $$RelationshipMilestonesTableCreateCompanionBuilder =
    RelationshipMilestonesCompanion Function({
      Value<int> milestoneId,
      required String userId,
      required int partnerId,
      required String milestoneType,
      required DateTime milestoneDate,
      Value<String?> description,
      Value<bool> isCelebrated,
      Value<String?> celebrationData,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
    });
typedef $$RelationshipMilestonesTableUpdateCompanionBuilder =
    RelationshipMilestonesCompanion Function({
      Value<int> milestoneId,
      Value<String> userId,
      Value<int> partnerId,
      Value<String> milestoneType,
      Value<DateTime> milestoneDate,
      Value<String?> description,
      Value<bool> isCelebrated,
      Value<String?> celebrationData,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
    });

class $$RelationshipMilestonesTableFilterComposer
    extends Composer<_$SafewordDatabase, $RelationshipMilestonesTable> {
  $$RelationshipMilestonesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get milestoneId => $composableBuilder(
    column: $table.milestoneId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get partnerId => $composableBuilder(
    column: $table.partnerId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get milestoneType => $composableBuilder(
    column: $table.milestoneType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get milestoneDate => $composableBuilder(
    column: $table.milestoneDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isCelebrated => $composableBuilder(
    column: $table.isCelebrated,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get celebrationData => $composableBuilder(
    column: $table.celebrationData,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$RelationshipMilestonesTableOrderingComposer
    extends Composer<_$SafewordDatabase, $RelationshipMilestonesTable> {
  $$RelationshipMilestonesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get milestoneId => $composableBuilder(
    column: $table.milestoneId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get partnerId => $composableBuilder(
    column: $table.partnerId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get milestoneType => $composableBuilder(
    column: $table.milestoneType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get milestoneDate => $composableBuilder(
    column: $table.milestoneDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isCelebrated => $composableBuilder(
    column: $table.isCelebrated,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get celebrationData => $composableBuilder(
    column: $table.celebrationData,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$RelationshipMilestonesTableAnnotationComposer
    extends Composer<_$SafewordDatabase, $RelationshipMilestonesTable> {
  $$RelationshipMilestonesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get milestoneId => $composableBuilder(
    column: $table.milestoneId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<int> get partnerId =>
      $composableBuilder(column: $table.partnerId, builder: (column) => column);

  GeneratedColumn<String> get milestoneType => $composableBuilder(
    column: $table.milestoneType,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get milestoneDate => $composableBuilder(
    column: $table.milestoneDate,
    builder: (column) => column,
  );

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isCelebrated => $composableBuilder(
    column: $table.isCelebrated,
    builder: (column) => column,
  );

  GeneratedColumn<String> get celebrationData => $composableBuilder(
    column: $table.celebrationData,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$RelationshipMilestonesTableTableManager
    extends
        RootTableManager<
          _$SafewordDatabase,
          $RelationshipMilestonesTable,
          RelationshipMilestone,
          $$RelationshipMilestonesTableFilterComposer,
          $$RelationshipMilestonesTableOrderingComposer,
          $$RelationshipMilestonesTableAnnotationComposer,
          $$RelationshipMilestonesTableCreateCompanionBuilder,
          $$RelationshipMilestonesTableUpdateCompanionBuilder,
          (
            RelationshipMilestone,
            BaseReferences<
              _$SafewordDatabase,
              $RelationshipMilestonesTable,
              RelationshipMilestone
            >,
          ),
          RelationshipMilestone,
          PrefetchHooks Function()
        > {
  $$RelationshipMilestonesTableTableManager(
    _$SafewordDatabase db,
    $RelationshipMilestonesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RelationshipMilestonesTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$RelationshipMilestonesTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$RelationshipMilestonesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> milestoneId = const Value.absent(),
                Value<String> userId = const Value.absent(),
                Value<int> partnerId = const Value.absent(),
                Value<String> milestoneType = const Value.absent(),
                Value<DateTime> milestoneDate = const Value.absent(),
                Value<String?> description = const Value.absent(),
                Value<bool> isCelebrated = const Value.absent(),
                Value<String?> celebrationData = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => RelationshipMilestonesCompanion(
                milestoneId: milestoneId,
                userId: userId,
                partnerId: partnerId,
                milestoneType: milestoneType,
                milestoneDate: milestoneDate,
                description: description,
                isCelebrated: isCelebrated,
                celebrationData: celebrationData,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> milestoneId = const Value.absent(),
                required String userId,
                required int partnerId,
                required String milestoneType,
                required DateTime milestoneDate,
                Value<String?> description = const Value.absent(),
                Value<bool> isCelebrated = const Value.absent(),
                Value<String?> celebrationData = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => RelationshipMilestonesCompanion.insert(
                milestoneId: milestoneId,
                userId: userId,
                partnerId: partnerId,
                milestoneType: milestoneType,
                milestoneDate: milestoneDate,
                description: description,
                isCelebrated: isCelebrated,
                celebrationData: celebrationData,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$RelationshipMilestonesTableProcessedTableManager =
    ProcessedTableManager<
      _$SafewordDatabase,
      $RelationshipMilestonesTable,
      RelationshipMilestone,
      $$RelationshipMilestonesTableFilterComposer,
      $$RelationshipMilestonesTableOrderingComposer,
      $$RelationshipMilestonesTableAnnotationComposer,
      $$RelationshipMilestonesTableCreateCompanionBuilder,
      $$RelationshipMilestonesTableUpdateCompanionBuilder,
      (
        RelationshipMilestone,
        BaseReferences<
          _$SafewordDatabase,
          $RelationshipMilestonesTable,
          RelationshipMilestone
        >,
      ),
      RelationshipMilestone,
      PrefetchHooks Function()
    >;
typedef $$StdTestDocumentsTableCreateCompanionBuilder =
    StdTestDocumentsCompanion Function({
      Value<int> documentId,
      required String userId,
      required String fileName,
      required String filePath,
      required int fileSizeBytes,
      required DateTime testDate,
      required DateTime healthcareVisitDate,
      required String testResultsJson,
      Value<bool> attestationSawHealthcareWorker,
      Value<bool> attestationTookRecommendedTests,
      Value<bool> attestationAccurateSummary,
      Value<DateTime?> attestationAcceptedAt,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
    });
typedef $$StdTestDocumentsTableUpdateCompanionBuilder =
    StdTestDocumentsCompanion Function({
      Value<int> documentId,
      Value<String> userId,
      Value<String> fileName,
      Value<String> filePath,
      Value<int> fileSizeBytes,
      Value<DateTime> testDate,
      Value<DateTime> healthcareVisitDate,
      Value<String> testResultsJson,
      Value<bool> attestationSawHealthcareWorker,
      Value<bool> attestationTookRecommendedTests,
      Value<bool> attestationAccurateSummary,
      Value<DateTime?> attestationAcceptedAt,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
    });

class $$StdTestDocumentsTableFilterComposer
    extends Composer<_$SafewordDatabase, $StdTestDocumentsTable> {
  $$StdTestDocumentsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get documentId => $composableBuilder(
    column: $table.documentId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fileName => $composableBuilder(
    column: $table.fileName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get filePath => $composableBuilder(
    column: $table.filePath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get fileSizeBytes => $composableBuilder(
    column: $table.fileSizeBytes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get testDate => $composableBuilder(
    column: $table.testDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get healthcareVisitDate => $composableBuilder(
    column: $table.healthcareVisitDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get testResultsJson => $composableBuilder(
    column: $table.testResultsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get attestationSawHealthcareWorker => $composableBuilder(
    column: $table.attestationSawHealthcareWorker,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get attestationTookRecommendedTests => $composableBuilder(
    column: $table.attestationTookRecommendedTests,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get attestationAccurateSummary => $composableBuilder(
    column: $table.attestationAccurateSummary,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get attestationAcceptedAt => $composableBuilder(
    column: $table.attestationAcceptedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$StdTestDocumentsTableOrderingComposer
    extends Composer<_$SafewordDatabase, $StdTestDocumentsTable> {
  $$StdTestDocumentsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get documentId => $composableBuilder(
    column: $table.documentId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fileName => $composableBuilder(
    column: $table.fileName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get filePath => $composableBuilder(
    column: $table.filePath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get fileSizeBytes => $composableBuilder(
    column: $table.fileSizeBytes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get testDate => $composableBuilder(
    column: $table.testDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get healthcareVisitDate => $composableBuilder(
    column: $table.healthcareVisitDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get testResultsJson => $composableBuilder(
    column: $table.testResultsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get attestationSawHealthcareWorker =>
      $composableBuilder(
        column: $table.attestationSawHealthcareWorker,
        builder: (column) => ColumnOrderings(column),
      );

  ColumnOrderings<bool> get attestationTookRecommendedTests =>
      $composableBuilder(
        column: $table.attestationTookRecommendedTests,
        builder: (column) => ColumnOrderings(column),
      );

  ColumnOrderings<bool> get attestationAccurateSummary => $composableBuilder(
    column: $table.attestationAccurateSummary,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get attestationAcceptedAt => $composableBuilder(
    column: $table.attestationAcceptedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$StdTestDocumentsTableAnnotationComposer
    extends Composer<_$SafewordDatabase, $StdTestDocumentsTable> {
  $$StdTestDocumentsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get documentId => $composableBuilder(
    column: $table.documentId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<String> get fileName =>
      $composableBuilder(column: $table.fileName, builder: (column) => column);

  GeneratedColumn<String> get filePath =>
      $composableBuilder(column: $table.filePath, builder: (column) => column);

  GeneratedColumn<int> get fileSizeBytes => $composableBuilder(
    column: $table.fileSizeBytes,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get testDate =>
      $composableBuilder(column: $table.testDate, builder: (column) => column);

  GeneratedColumn<DateTime> get healthcareVisitDate => $composableBuilder(
    column: $table.healthcareVisitDate,
    builder: (column) => column,
  );

  GeneratedColumn<String> get testResultsJson => $composableBuilder(
    column: $table.testResultsJson,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get attestationSawHealthcareWorker =>
      $composableBuilder(
        column: $table.attestationSawHealthcareWorker,
        builder: (column) => column,
      );

  GeneratedColumn<bool> get attestationTookRecommendedTests =>
      $composableBuilder(
        column: $table.attestationTookRecommendedTests,
        builder: (column) => column,
      );

  GeneratedColumn<bool> get attestationAccurateSummary => $composableBuilder(
    column: $table.attestationAccurateSummary,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get attestationAcceptedAt => $composableBuilder(
    column: $table.attestationAcceptedAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$StdTestDocumentsTableTableManager
    extends
        RootTableManager<
          _$SafewordDatabase,
          $StdTestDocumentsTable,
          StdTestDocument,
          $$StdTestDocumentsTableFilterComposer,
          $$StdTestDocumentsTableOrderingComposer,
          $$StdTestDocumentsTableAnnotationComposer,
          $$StdTestDocumentsTableCreateCompanionBuilder,
          $$StdTestDocumentsTableUpdateCompanionBuilder,
          (
            StdTestDocument,
            BaseReferences<
              _$SafewordDatabase,
              $StdTestDocumentsTable,
              StdTestDocument
            >,
          ),
          StdTestDocument,
          PrefetchHooks Function()
        > {
  $$StdTestDocumentsTableTableManager(
    _$SafewordDatabase db,
    $StdTestDocumentsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$StdTestDocumentsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$StdTestDocumentsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$StdTestDocumentsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> documentId = const Value.absent(),
                Value<String> userId = const Value.absent(),
                Value<String> fileName = const Value.absent(),
                Value<String> filePath = const Value.absent(),
                Value<int> fileSizeBytes = const Value.absent(),
                Value<DateTime> testDate = const Value.absent(),
                Value<DateTime> healthcareVisitDate = const Value.absent(),
                Value<String> testResultsJson = const Value.absent(),
                Value<bool> attestationSawHealthcareWorker =
                    const Value.absent(),
                Value<bool> attestationTookRecommendedTests =
                    const Value.absent(),
                Value<bool> attestationAccurateSummary = const Value.absent(),
                Value<DateTime?> attestationAcceptedAt = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => StdTestDocumentsCompanion(
                documentId: documentId,
                userId: userId,
                fileName: fileName,
                filePath: filePath,
                fileSizeBytes: fileSizeBytes,
                testDate: testDate,
                healthcareVisitDate: healthcareVisitDate,
                testResultsJson: testResultsJson,
                attestationSawHealthcareWorker: attestationSawHealthcareWorker,
                attestationTookRecommendedTests:
                    attestationTookRecommendedTests,
                attestationAccurateSummary: attestationAccurateSummary,
                attestationAcceptedAt: attestationAcceptedAt,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> documentId = const Value.absent(),
                required String userId,
                required String fileName,
                required String filePath,
                required int fileSizeBytes,
                required DateTime testDate,
                required DateTime healthcareVisitDate,
                required String testResultsJson,
                Value<bool> attestationSawHealthcareWorker =
                    const Value.absent(),
                Value<bool> attestationTookRecommendedTests =
                    const Value.absent(),
                Value<bool> attestationAccurateSummary = const Value.absent(),
                Value<DateTime?> attestationAcceptedAt = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => StdTestDocumentsCompanion.insert(
                documentId: documentId,
                userId: userId,
                fileName: fileName,
                filePath: filePath,
                fileSizeBytes: fileSizeBytes,
                testDate: testDate,
                healthcareVisitDate: healthcareVisitDate,
                testResultsJson: testResultsJson,
                attestationSawHealthcareWorker: attestationSawHealthcareWorker,
                attestationTookRecommendedTests:
                    attestationTookRecommendedTests,
                attestationAccurateSummary: attestationAccurateSummary,
                attestationAcceptedAt: attestationAcceptedAt,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$StdTestDocumentsTableProcessedTableManager =
    ProcessedTableManager<
      _$SafewordDatabase,
      $StdTestDocumentsTable,
      StdTestDocument,
      $$StdTestDocumentsTableFilterComposer,
      $$StdTestDocumentsTableOrderingComposer,
      $$StdTestDocumentsTableAnnotationComposer,
      $$StdTestDocumentsTableCreateCompanionBuilder,
      $$StdTestDocumentsTableUpdateCompanionBuilder,
      (
        StdTestDocument,
        BaseReferences<
          _$SafewordDatabase,
          $StdTestDocumentsTable,
          StdTestDocument
        >,
      ),
      StdTestDocument,
      PrefetchHooks Function()
    >;
typedef $$StdTestReminderSettingsTableCreateCompanionBuilder =
    StdTestReminderSettingsCompanion Function({
      Value<int> settingId,
      required String userId,
      Value<bool> reminderEnabled,
      Value<int> reminderFrequencyDays,
      Value<DateTime?> lastReminderSent,
      Value<DateTime?> nextReminderDate,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
    });
typedef $$StdTestReminderSettingsTableUpdateCompanionBuilder =
    StdTestReminderSettingsCompanion Function({
      Value<int> settingId,
      Value<String> userId,
      Value<bool> reminderEnabled,
      Value<int> reminderFrequencyDays,
      Value<DateTime?> lastReminderSent,
      Value<DateTime?> nextReminderDate,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
    });

class $$StdTestReminderSettingsTableFilterComposer
    extends Composer<_$SafewordDatabase, $StdTestReminderSettingsTable> {
  $$StdTestReminderSettingsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get settingId => $composableBuilder(
    column: $table.settingId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get reminderEnabled => $composableBuilder(
    column: $table.reminderEnabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get reminderFrequencyDays => $composableBuilder(
    column: $table.reminderFrequencyDays,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastReminderSent => $composableBuilder(
    column: $table.lastReminderSent,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get nextReminderDate => $composableBuilder(
    column: $table.nextReminderDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$StdTestReminderSettingsTableOrderingComposer
    extends Composer<_$SafewordDatabase, $StdTestReminderSettingsTable> {
  $$StdTestReminderSettingsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get settingId => $composableBuilder(
    column: $table.settingId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get reminderEnabled => $composableBuilder(
    column: $table.reminderEnabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get reminderFrequencyDays => $composableBuilder(
    column: $table.reminderFrequencyDays,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastReminderSent => $composableBuilder(
    column: $table.lastReminderSent,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get nextReminderDate => $composableBuilder(
    column: $table.nextReminderDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$StdTestReminderSettingsTableAnnotationComposer
    extends Composer<_$SafewordDatabase, $StdTestReminderSettingsTable> {
  $$StdTestReminderSettingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get settingId =>
      $composableBuilder(column: $table.settingId, builder: (column) => column);

  GeneratedColumn<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<bool> get reminderEnabled => $composableBuilder(
    column: $table.reminderEnabled,
    builder: (column) => column,
  );

  GeneratedColumn<int> get reminderFrequencyDays => $composableBuilder(
    column: $table.reminderFrequencyDays,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get lastReminderSent => $composableBuilder(
    column: $table.lastReminderSent,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get nextReminderDate => $composableBuilder(
    column: $table.nextReminderDate,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$StdTestReminderSettingsTableTableManager
    extends
        RootTableManager<
          _$SafewordDatabase,
          $StdTestReminderSettingsTable,
          StdTestReminderSetting,
          $$StdTestReminderSettingsTableFilterComposer,
          $$StdTestReminderSettingsTableOrderingComposer,
          $$StdTestReminderSettingsTableAnnotationComposer,
          $$StdTestReminderSettingsTableCreateCompanionBuilder,
          $$StdTestReminderSettingsTableUpdateCompanionBuilder,
          (
            StdTestReminderSetting,
            BaseReferences<
              _$SafewordDatabase,
              $StdTestReminderSettingsTable,
              StdTestReminderSetting
            >,
          ),
          StdTestReminderSetting,
          PrefetchHooks Function()
        > {
  $$StdTestReminderSettingsTableTableManager(
    _$SafewordDatabase db,
    $StdTestReminderSettingsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$StdTestReminderSettingsTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$StdTestReminderSettingsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$StdTestReminderSettingsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> settingId = const Value.absent(),
                Value<String> userId = const Value.absent(),
                Value<bool> reminderEnabled = const Value.absent(),
                Value<int> reminderFrequencyDays = const Value.absent(),
                Value<DateTime?> lastReminderSent = const Value.absent(),
                Value<DateTime?> nextReminderDate = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => StdTestReminderSettingsCompanion(
                settingId: settingId,
                userId: userId,
                reminderEnabled: reminderEnabled,
                reminderFrequencyDays: reminderFrequencyDays,
                lastReminderSent: lastReminderSent,
                nextReminderDate: nextReminderDate,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> settingId = const Value.absent(),
                required String userId,
                Value<bool> reminderEnabled = const Value.absent(),
                Value<int> reminderFrequencyDays = const Value.absent(),
                Value<DateTime?> lastReminderSent = const Value.absent(),
                Value<DateTime?> nextReminderDate = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => StdTestReminderSettingsCompanion.insert(
                settingId: settingId,
                userId: userId,
                reminderEnabled: reminderEnabled,
                reminderFrequencyDays: reminderFrequencyDays,
                lastReminderSent: lastReminderSent,
                nextReminderDate: nextReminderDate,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$StdTestReminderSettingsTableProcessedTableManager =
    ProcessedTableManager<
      _$SafewordDatabase,
      $StdTestReminderSettingsTable,
      StdTestReminderSetting,
      $$StdTestReminderSettingsTableFilterComposer,
      $$StdTestReminderSettingsTableOrderingComposer,
      $$StdTestReminderSettingsTableAnnotationComposer,
      $$StdTestReminderSettingsTableCreateCompanionBuilder,
      $$StdTestReminderSettingsTableUpdateCompanionBuilder,
      (
        StdTestReminderSetting,
        BaseReferences<
          _$SafewordDatabase,
          $StdTestReminderSettingsTable,
          StdTestReminderSetting
        >,
      ),
      StdTestReminderSetting,
      PrefetchHooks Function()
    >;
typedef $$ProceptivityStatesTableCreateCompanionBuilder =
    ProceptivityStatesCompanion Function({
      Value<int> stateId,
      required int partnerId,
      Value<String> myStatus,
      Value<String> myStatusMode,
      Value<String?> manualExpiresAt,
      Value<String?> myStatusUpdatedAt,
      Value<String?> partnerStatus,
      Value<String?> partnerStatusUpdatedAt,
      Value<String?> lastSuggestionAt,
      required String createdAt,
      required String updatedAt,
    });
typedef $$ProceptivityStatesTableUpdateCompanionBuilder =
    ProceptivityStatesCompanion Function({
      Value<int> stateId,
      Value<int> partnerId,
      Value<String> myStatus,
      Value<String> myStatusMode,
      Value<String?> manualExpiresAt,
      Value<String?> myStatusUpdatedAt,
      Value<String?> partnerStatus,
      Value<String?> partnerStatusUpdatedAt,
      Value<String?> lastSuggestionAt,
      Value<String> createdAt,
      Value<String> updatedAt,
    });

class $$ProceptivityStatesTableFilterComposer
    extends Composer<_$SafewordDatabase, $ProceptivityStatesTable> {
  $$ProceptivityStatesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get stateId => $composableBuilder(
    column: $table.stateId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get partnerId => $composableBuilder(
    column: $table.partnerId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get myStatus => $composableBuilder(
    column: $table.myStatus,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get myStatusMode => $composableBuilder(
    column: $table.myStatusMode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get manualExpiresAt => $composableBuilder(
    column: $table.manualExpiresAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get myStatusUpdatedAt => $composableBuilder(
    column: $table.myStatusUpdatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get partnerStatus => $composableBuilder(
    column: $table.partnerStatus,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get partnerStatusUpdatedAt => $composableBuilder(
    column: $table.partnerStatusUpdatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastSuggestionAt => $composableBuilder(
    column: $table.lastSuggestionAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ProceptivityStatesTableOrderingComposer
    extends Composer<_$SafewordDatabase, $ProceptivityStatesTable> {
  $$ProceptivityStatesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get stateId => $composableBuilder(
    column: $table.stateId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get partnerId => $composableBuilder(
    column: $table.partnerId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get myStatus => $composableBuilder(
    column: $table.myStatus,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get myStatusMode => $composableBuilder(
    column: $table.myStatusMode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get manualExpiresAt => $composableBuilder(
    column: $table.manualExpiresAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get myStatusUpdatedAt => $composableBuilder(
    column: $table.myStatusUpdatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get partnerStatus => $composableBuilder(
    column: $table.partnerStatus,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get partnerStatusUpdatedAt => $composableBuilder(
    column: $table.partnerStatusUpdatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastSuggestionAt => $composableBuilder(
    column: $table.lastSuggestionAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ProceptivityStatesTableAnnotationComposer
    extends Composer<_$SafewordDatabase, $ProceptivityStatesTable> {
  $$ProceptivityStatesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get stateId =>
      $composableBuilder(column: $table.stateId, builder: (column) => column);

  GeneratedColumn<int> get partnerId =>
      $composableBuilder(column: $table.partnerId, builder: (column) => column);

  GeneratedColumn<String> get myStatus =>
      $composableBuilder(column: $table.myStatus, builder: (column) => column);

  GeneratedColumn<String> get myStatusMode => $composableBuilder(
    column: $table.myStatusMode,
    builder: (column) => column,
  );

  GeneratedColumn<String> get manualExpiresAt => $composableBuilder(
    column: $table.manualExpiresAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get myStatusUpdatedAt => $composableBuilder(
    column: $table.myStatusUpdatedAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get partnerStatus => $composableBuilder(
    column: $table.partnerStatus,
    builder: (column) => column,
  );

  GeneratedColumn<String> get partnerStatusUpdatedAt => $composableBuilder(
    column: $table.partnerStatusUpdatedAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get lastSuggestionAt => $composableBuilder(
    column: $table.lastSuggestionAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$ProceptivityStatesTableTableManager
    extends
        RootTableManager<
          _$SafewordDatabase,
          $ProceptivityStatesTable,
          ProceptivityState,
          $$ProceptivityStatesTableFilterComposer,
          $$ProceptivityStatesTableOrderingComposer,
          $$ProceptivityStatesTableAnnotationComposer,
          $$ProceptivityStatesTableCreateCompanionBuilder,
          $$ProceptivityStatesTableUpdateCompanionBuilder,
          (
            ProceptivityState,
            BaseReferences<
              _$SafewordDatabase,
              $ProceptivityStatesTable,
              ProceptivityState
            >,
          ),
          ProceptivityState,
          PrefetchHooks Function()
        > {
  $$ProceptivityStatesTableTableManager(
    _$SafewordDatabase db,
    $ProceptivityStatesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ProceptivityStatesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ProceptivityStatesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ProceptivityStatesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> stateId = const Value.absent(),
                Value<int> partnerId = const Value.absent(),
                Value<String> myStatus = const Value.absent(),
                Value<String> myStatusMode = const Value.absent(),
                Value<String?> manualExpiresAt = const Value.absent(),
                Value<String?> myStatusUpdatedAt = const Value.absent(),
                Value<String?> partnerStatus = const Value.absent(),
                Value<String?> partnerStatusUpdatedAt = const Value.absent(),
                Value<String?> lastSuggestionAt = const Value.absent(),
                Value<String> createdAt = const Value.absent(),
                Value<String> updatedAt = const Value.absent(),
              }) => ProceptivityStatesCompanion(
                stateId: stateId,
                partnerId: partnerId,
                myStatus: myStatus,
                myStatusMode: myStatusMode,
                manualExpiresAt: manualExpiresAt,
                myStatusUpdatedAt: myStatusUpdatedAt,
                partnerStatus: partnerStatus,
                partnerStatusUpdatedAt: partnerStatusUpdatedAt,
                lastSuggestionAt: lastSuggestionAt,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> stateId = const Value.absent(),
                required int partnerId,
                Value<String> myStatus = const Value.absent(),
                Value<String> myStatusMode = const Value.absent(),
                Value<String?> manualExpiresAt = const Value.absent(),
                Value<String?> myStatusUpdatedAt = const Value.absent(),
                Value<String?> partnerStatus = const Value.absent(),
                Value<String?> partnerStatusUpdatedAt = const Value.absent(),
                Value<String?> lastSuggestionAt = const Value.absent(),
                required String createdAt,
                required String updatedAt,
              }) => ProceptivityStatesCompanion.insert(
                stateId: stateId,
                partnerId: partnerId,
                myStatus: myStatus,
                myStatusMode: myStatusMode,
                manualExpiresAt: manualExpiresAt,
                myStatusUpdatedAt: myStatusUpdatedAt,
                partnerStatus: partnerStatus,
                partnerStatusUpdatedAt: partnerStatusUpdatedAt,
                lastSuggestionAt: lastSuggestionAt,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ProceptivityStatesTableProcessedTableManager =
    ProcessedTableManager<
      _$SafewordDatabase,
      $ProceptivityStatesTable,
      ProceptivityState,
      $$ProceptivityStatesTableFilterComposer,
      $$ProceptivityStatesTableOrderingComposer,
      $$ProceptivityStatesTableAnnotationComposer,
      $$ProceptivityStatesTableCreateCompanionBuilder,
      $$ProceptivityStatesTableUpdateCompanionBuilder,
      (
        ProceptivityState,
        BaseReferences<
          _$SafewordDatabase,
          $ProceptivityStatesTable,
          ProceptivityState
        >,
      ),
      ProceptivityState,
      PrefetchHooks Function()
    >;
typedef $$ProceptivitySchedulesTableCreateCompanionBuilder =
    ProceptivitySchedulesCompanion Function({
      Value<int> scheduleId,
      required int partnerId,
      required int dayOfWeek,
      required int startMinute,
      required int endMinute,
      Value<String> windowStatus,
      Value<bool> isActive,
      required String createdAt,
      required String updatedAt,
    });
typedef $$ProceptivitySchedulesTableUpdateCompanionBuilder =
    ProceptivitySchedulesCompanion Function({
      Value<int> scheduleId,
      Value<int> partnerId,
      Value<int> dayOfWeek,
      Value<int> startMinute,
      Value<int> endMinute,
      Value<String> windowStatus,
      Value<bool> isActive,
      Value<String> createdAt,
      Value<String> updatedAt,
    });

class $$ProceptivitySchedulesTableFilterComposer
    extends Composer<_$SafewordDatabase, $ProceptivitySchedulesTable> {
  $$ProceptivitySchedulesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get scheduleId => $composableBuilder(
    column: $table.scheduleId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get partnerId => $composableBuilder(
    column: $table.partnerId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get dayOfWeek => $composableBuilder(
    column: $table.dayOfWeek,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get startMinute => $composableBuilder(
    column: $table.startMinute,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get endMinute => $composableBuilder(
    column: $table.endMinute,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get windowStatus => $composableBuilder(
    column: $table.windowStatus,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isActive => $composableBuilder(
    column: $table.isActive,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ProceptivitySchedulesTableOrderingComposer
    extends Composer<_$SafewordDatabase, $ProceptivitySchedulesTable> {
  $$ProceptivitySchedulesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get scheduleId => $composableBuilder(
    column: $table.scheduleId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get partnerId => $composableBuilder(
    column: $table.partnerId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get dayOfWeek => $composableBuilder(
    column: $table.dayOfWeek,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get startMinute => $composableBuilder(
    column: $table.startMinute,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get endMinute => $composableBuilder(
    column: $table.endMinute,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get windowStatus => $composableBuilder(
    column: $table.windowStatus,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isActive => $composableBuilder(
    column: $table.isActive,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ProceptivitySchedulesTableAnnotationComposer
    extends Composer<_$SafewordDatabase, $ProceptivitySchedulesTable> {
  $$ProceptivitySchedulesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get scheduleId => $composableBuilder(
    column: $table.scheduleId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get partnerId =>
      $composableBuilder(column: $table.partnerId, builder: (column) => column);

  GeneratedColumn<int> get dayOfWeek =>
      $composableBuilder(column: $table.dayOfWeek, builder: (column) => column);

  GeneratedColumn<int> get startMinute => $composableBuilder(
    column: $table.startMinute,
    builder: (column) => column,
  );

  GeneratedColumn<int> get endMinute =>
      $composableBuilder(column: $table.endMinute, builder: (column) => column);

  GeneratedColumn<String> get windowStatus => $composableBuilder(
    column: $table.windowStatus,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isActive =>
      $composableBuilder(column: $table.isActive, builder: (column) => column);

  GeneratedColumn<String> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$ProceptivitySchedulesTableTableManager
    extends
        RootTableManager<
          _$SafewordDatabase,
          $ProceptivitySchedulesTable,
          ProceptivitySchedule,
          $$ProceptivitySchedulesTableFilterComposer,
          $$ProceptivitySchedulesTableOrderingComposer,
          $$ProceptivitySchedulesTableAnnotationComposer,
          $$ProceptivitySchedulesTableCreateCompanionBuilder,
          $$ProceptivitySchedulesTableUpdateCompanionBuilder,
          (
            ProceptivitySchedule,
            BaseReferences<
              _$SafewordDatabase,
              $ProceptivitySchedulesTable,
              ProceptivitySchedule
            >,
          ),
          ProceptivitySchedule,
          PrefetchHooks Function()
        > {
  $$ProceptivitySchedulesTableTableManager(
    _$SafewordDatabase db,
    $ProceptivitySchedulesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ProceptivitySchedulesTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$ProceptivitySchedulesTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$ProceptivitySchedulesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> scheduleId = const Value.absent(),
                Value<int> partnerId = const Value.absent(),
                Value<int> dayOfWeek = const Value.absent(),
                Value<int> startMinute = const Value.absent(),
                Value<int> endMinute = const Value.absent(),
                Value<String> windowStatus = const Value.absent(),
                Value<bool> isActive = const Value.absent(),
                Value<String> createdAt = const Value.absent(),
                Value<String> updatedAt = const Value.absent(),
              }) => ProceptivitySchedulesCompanion(
                scheduleId: scheduleId,
                partnerId: partnerId,
                dayOfWeek: dayOfWeek,
                startMinute: startMinute,
                endMinute: endMinute,
                windowStatus: windowStatus,
                isActive: isActive,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> scheduleId = const Value.absent(),
                required int partnerId,
                required int dayOfWeek,
                required int startMinute,
                required int endMinute,
                Value<String> windowStatus = const Value.absent(),
                Value<bool> isActive = const Value.absent(),
                required String createdAt,
                required String updatedAt,
              }) => ProceptivitySchedulesCompanion.insert(
                scheduleId: scheduleId,
                partnerId: partnerId,
                dayOfWeek: dayOfWeek,
                startMinute: startMinute,
                endMinute: endMinute,
                windowStatus: windowStatus,
                isActive: isActive,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ProceptivitySchedulesTableProcessedTableManager =
    ProcessedTableManager<
      _$SafewordDatabase,
      $ProceptivitySchedulesTable,
      ProceptivitySchedule,
      $$ProceptivitySchedulesTableFilterComposer,
      $$ProceptivitySchedulesTableOrderingComposer,
      $$ProceptivitySchedulesTableAnnotationComposer,
      $$ProceptivitySchedulesTableCreateCompanionBuilder,
      $$ProceptivitySchedulesTableUpdateCompanionBuilder,
      (
        ProceptivitySchedule,
        BaseReferences<
          _$SafewordDatabase,
          $ProceptivitySchedulesTable,
          ProceptivitySchedule
        >,
      ),
      ProceptivitySchedule,
      PrefetchHooks Function()
    >;

class $SafewordDatabaseManager {
  final _$SafewordDatabase _db;
  $SafewordDatabaseManager(this._db);
  $$UsersTableTableManager get users =>
      $$UsersTableTableManager(_db, _db.users);
  $$PartnerConnectionsTableTableManager get partnerConnections =>
      $$PartnerConnectionsTableTableManager(_db, _db.partnerConnections);
  $$GeoLocationsTableTableManager get geoLocations =>
      $$GeoLocationsTableTableManager(_db, _db.geoLocations);
  $$SpeakerEmbeddingsTableTableManager get speakerEmbeddings =>
      $$SpeakerEmbeddingsTableTableManager(_db, _db.speakerEmbeddings);
  $$ConsentTypesTableTableManager get consentTypes =>
      $$ConsentTypesTableTableManager(_db, _db.consentTypes);
  $$ConsentDocumentsTableTableManager get consentDocuments =>
      $$ConsentDocumentsTableTableManager(_db, _db.consentDocuments);
  $$UserConsentsTableTableManager get userConsents =>
      $$UserConsentsTableTableManager(_db, _db.userConsents);
  $$UserAchievementsTableTableManager get userAchievements =>
      $$UserAchievementsTableTableManager(_db, _db.userAchievements);
  $$ConsentSessionsTableTableManager get consentSessions =>
      $$ConsentSessionsTableTableManager(_db, _db.consentSessions);
  $$SafewordEventsTableTableManager get safewordEvents =>
      $$SafewordEventsTableTableManager(_db, _db.safewordEvents);
  $$ConflictRecordingsTableTableManager get conflictRecordings =>
      $$ConflictRecordingsTableTableManager(_db, _db.conflictRecordings);
  $$PartnersTableTableManager get partners =>
      $$PartnersTableTableManager(_db, _db.partners);
  $$PartnerVerificationsTableTableManager get partnerVerifications =>
      $$PartnerVerificationsTableTableManager(_db, _db.partnerVerifications);
  $$PartnerDevicesTableTableManager get partnerDevices =>
      $$PartnerDevicesTableTableManager(_db, _db.partnerDevices);
  $$PartnerRelationshipsTableTableManager get partnerRelationships =>
      $$PartnerRelationshipsTableTableManager(_db, _db.partnerRelationships);
  $$SessionFollowupDataTableTableTableManager get sessionFollowupDataTable =>
      $$SessionFollowupDataTableTableTableManager(
        _db,
        _db.sessionFollowupDataTable,
      );
  $$UserRetentionPreferencesTableTableManager get userRetentionPreferences =>
      $$UserRetentionPreferencesTableTableManager(
        _db,
        _db.userRetentionPreferences,
      );
  $$PartnerConsentConfigsTableTableManager get partnerConsentConfigs =>
      $$PartnerConsentConfigsTableTableManager(_db, _db.partnerConsentConfigs);
  $$ConsentTopicRegistriesTableTableManager get consentTopicRegistries =>
      $$ConsentTopicRegistriesTableTableManager(
        _db,
        _db.consentTopicRegistries,
      );
  $$RelationshipMilestonesTableTableManager get relationshipMilestones =>
      $$RelationshipMilestonesTableTableManager(
        _db,
        _db.relationshipMilestones,
      );
  $$StdTestDocumentsTableTableManager get stdTestDocuments =>
      $$StdTestDocumentsTableTableManager(_db, _db.stdTestDocuments);
  $$StdTestReminderSettingsTableTableManager get stdTestReminderSettings =>
      $$StdTestReminderSettingsTableTableManager(
        _db,
        _db.stdTestReminderSettings,
      );
  $$ProceptivityStatesTableTableManager get proceptivityStates =>
      $$ProceptivityStatesTableTableManager(_db, _db.proceptivityStates);
  $$ProceptivitySchedulesTableTableManager get proceptivitySchedules =>
      $$ProceptivitySchedulesTableTableManager(_db, _db.proceptivitySchedules);
}
