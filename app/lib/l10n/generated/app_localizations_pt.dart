// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get appName => 'Sore Today';

  @override
  String get ppSearchHint => 'Buscar por nome';

  @override
  String ppCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count planos',
      one: '$count plano',
    );
    return '$_temp0';
  }

  @override
  String ppShowResults(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Mostrar $count planos',
      one: 'Mostrar $count plano',
      zero: 'Nenhum plano serve',
    );
    return '$_temp0';
  }

  @override
  String get ppType => 'Tipo';

  @override
  String get ppTypePrograms => 'Programas';

  @override
  String get ppTypeOneMuscle => 'Um grupo muscular';

  @override
  String get ppTypeRoutines => 'Rotinas';

  @override
  String get ppDays => 'Dias por semana';

  @override
  String ppDaysOf(String days) {
    return '$days dias por semana';
  }

  @override
  String ppOr(String first, String last) {
    return '$first ou $last';
  }

  @override
  String get ppFor => 'Para quem é';

  @override
  String get ppForAnyone => 'Qualquer pessoa';

  @override
  String get ppForWomen => 'Mulheres';

  @override
  String get ppForMen => 'Homens';

  @override
  String get ppMadeForWomen => 'Para mulheres';

  @override
  String get ppMadeForMen => 'Para homens';

  @override
  String get ppAllLevels => 'Todos os níveis';

  @override
  String ppLevelRange(String from, String to) {
    return '$from a $to';
  }

  @override
  String get ppNothingTitle => 'Nenhum plano atende a tudo isso';

  @override
  String ppNothingLeaveOut(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Tire um destes filtros:',
      one: 'Tire este filtro:',
    );
    return '$_temp0';
  }

  @override
  String get ppNothingMore => 'Tente outro nome ou menos filtros.';

  @override
  String get ppInRoutines => 'Nas suas rotinas';

  @override
  String get ppFolderOwned =>
      'Você já tem rotinas desta pasta. Adicionar de novo cria uma cópia e deixa as suas como estão.';

  @override
  String get ppPlanOwned =>
      'Você já tem este plano. Adicionar de novo cria uma cópia e deixa o seu como está.';

  @override
  String ppAddFolder(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Adicionar pasta com $count rotinas',
      one: 'Adicionar pasta com $count rotina',
    );
    return '$_temp0';
  }

  @override
  String get ppFolderLoadFailed => 'Não foi possível ler esta pasta.';

  @override
  String get ppAddCopy => 'Adicionar outra cópia';

  @override
  String ppAddRoutine(String name) {
    return 'Adicionar $name';
  }

  @override
  String bpDaysPerWeek(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dias por semana',
      one: '$count dia por semana',
    );
    return '$_temp0';
  }

  @override
  String bpDaysPerWeekRange(int fewest, int most) {
    return '$fewest–$most dias por semana';
  }

  @override
  String get bpOwned => 'Nos seus programas';

  @override
  String get bpOwnedNote =>
      'Você já tem este programa. A sua cópia mantém suas semanas, ciclos e treinos.';

  @override
  String get bpStart => 'Começar programa';

  @override
  String get bpOpen => 'Abrir meu programa';

  @override
  String bpWeekOf(String unit, int week, String label) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Ciclo',
      'other': 'Semana',
    });
    return '$_temp0 $week · $label';
  }

  @override
  String get bpLoadFailed => 'Não foi possível ler este programa.';

  @override
  String get weekPlanTitle => 'Plano da semana';

  @override
  String get weekThisWeek => 'Esta semana';

  @override
  String get weekEdit => 'Editar plano';

  @override
  String get weekRestDay => 'Dia de descanso';

  @override
  String get weekToday => 'Hoje';

  @override
  String get weekStart => 'Começar';

  @override
  String weekStartRoutine(String routine) {
    return 'Começar $routine';
  }

  @override
  String get weekDone => 'Feito';

  @override
  String get weekDoneToday => 'Feito hoje';

  @override
  String weekMovedFrom(String day) {
    return 'Movido de: $day';
  }

  @override
  String weekMovedTo(String day) {
    return 'Movido para: $day';
  }

  @override
  String get weekMove => 'Mover para outro dia';

  @override
  String weekMoveTitle(String routine) {
    return 'Mover $routine para';
  }

  @override
  String get weekMoveHere => 'Mover um treino para cá';

  @override
  String get weekMoveHereTitle => 'Qual treino?';

  @override
  String get weekMoveHint => 'Só esta semana muda';

  @override
  String get weekUndoMoves => 'Desfazer as mudanças desta semana';

  @override
  String get weekPlanYourWeek => 'Planeje sua semana';

  @override
  String get weekPlanYourWeekHint =>
      'Dê uma rotina a cada dia de treino e a tela Hoje sabe o que vem.';

  @override
  String get weekEditorHint =>
      'Escolha uma rotina para cada dia em que você treina; os outros são dias de descanso. Mover um treino na tela Hoje muda só aquela semana.';

  @override
  String get weekProgramNote =>
      'Você está seguindo um programa, então a tela Hoje mostra os dias dele. O plano da semana assume quando não há programa ativo ou quando o seu está pausado.';

  @override
  String weekTrainingDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dias de treino por semana',
      one: '$count dia de treino por semana',
      zero: 'Nenhum dia de treino ainda',
    );
    return '$_temp0';
  }

  @override
  String get weekRoutines => 'Suas rotinas';

  @override
  String get weekNoRoutines =>
      'Crie uma rotina primeiro; o plano da semana é montado com as suas rotinas.';

  @override
  String get bodyTitle => 'Peso corporal';

  @override
  String get bodyLatest => 'Último';

  @override
  String get bodyLog => 'Registrar peso';

  @override
  String get bodyLogFirst => 'Registre seu peso corporal';

  @override
  String get bodyLogFirstHint =>
      'Acompanhe ao longo do tempo e rumo a uma meta';

  @override
  String get bodyNewTitle => 'Nova pesagem';

  @override
  String get bodyEditTitle => 'Editar pesagem';

  @override
  String bodyWeightField(String unit) {
    return 'Peso ($unit)';
  }

  @override
  String get bodyDate => 'Data';

  @override
  String get bodyInvalid => 'Digite um peso';

  @override
  String get bodyReplaces => 'Isto substitui a pesagem desse dia.';

  @override
  String get bodySave => 'Salvar';

  @override
  String get bodyDelete => 'Excluir pesagem';

  @override
  String get bodyDeleted => 'Pesagem excluída';

  @override
  String get bodyHistory => 'Pesagens';

  @override
  String get bodyEmpty => 'Nenhuma pesagem ainda.';

  @override
  String get bodyChartNeedsTwo =>
      'O gráfico aparece depois da segunda pesagem.';

  @override
  String get bodyToday => 'Hoje';

  @override
  String get bodyYesterday => 'Ontem';

  @override
  String get bodyGoalTitle => 'Meta de peso';

  @override
  String get bodyGoalHint =>
      'Mudanças em direção à meta aparecem em verde; na direção contrária, em âmbar.';

  @override
  String get bodyGoalNone => 'Sem meta';

  @override
  String bodyGoalIs(String weight) {
    return 'Meta $weight';
  }

  @override
  String bodyGoalLeft(String amount) {
    return 'faltam $amount';
  }

  @override
  String get bodyGoalReached => 'atingida';

  @override
  String get bodyGoalClear => 'Remover meta';

  @override
  String get bodyAreaTitle => 'Corpo';

  @override
  String get bodyTabWeight => 'Peso';

  @override
  String get bodyTabMeasurements => 'Medidas';

  @override
  String get bodyTabPhotos => 'Fotos';

  @override
  String get measureBodyFat => 'Gordura corporal';

  @override
  String get measureNeck => 'Pescoço';

  @override
  String get measureShoulders => 'Ombros';

  @override
  String get measureChest => 'Peito';

  @override
  String get measureWaist => 'Cintura';

  @override
  String get measureHips => 'Quadril';

  @override
  String get measureBicepsLeft => 'Bíceps esquerdo';

  @override
  String get measureBicepsRight => 'Bíceps direito';

  @override
  String get measureForearmLeft => 'Antebraço esquerdo';

  @override
  String get measureForearmRight => 'Antebraço direito';

  @override
  String get measureThighLeft => 'Coxa esquerda';

  @override
  String get measureThighRight => 'Coxa direita';

  @override
  String get measureCalfLeft => 'Panturrilha esquerda';

  @override
  String get measureCalfRight => 'Panturrilha direita';

  @override
  String get measureLog => 'Registrar medidas';

  @override
  String get measureNewTitle => 'Novas medidas';

  @override
  String get measureNewHint =>
      'Preencha o que você mediu; deixe o resto em branco.';

  @override
  String get measureEditTitle => 'Editar medida';

  @override
  String get measureEmpty =>
      'Nenhuma medida ainda. Meça de vez em quando para ver como seu corpo muda.';

  @override
  String get measureNever => 'Não medido';

  @override
  String get measureInvalid => 'Digite um valor plausível';

  @override
  String get measureReplaces => 'Substitui o que você registrou nesse dia.';

  @override
  String get measureDelete => 'Excluir medida';

  @override
  String get measureDeleted => 'Medida excluída';

  @override
  String get measureHistory => 'Histórico';

  @override
  String get measureChartNeedsTwo =>
      'O gráfico aparece depois da segunda medida.';

  @override
  String get photoAdd => 'Adicionar foto';

  @override
  String get photoTake => 'Tirar foto';

  @override
  String get photoPick => 'Escolher da galeria';

  @override
  String get photoPrivacy =>
      'As fotos de progresso ficam neste celular. Elas nunca são enviadas, sincronizadas nem incluídas nos backups e exportações deste app.';

  @override
  String get photoEmpty =>
      'Nenhuma foto de progresso ainda. Tire uma a cada poucas semanas, com a mesma luz e a mesma pose.';

  @override
  String get photoPoseFront => 'Frente';

  @override
  String get photoPoseSide => 'Lado';

  @override
  String get photoPoseBack => 'Costas';

  @override
  String get photoPoseNone => 'Sem pose';

  @override
  String get photoPose => 'Pose';

  @override
  String get photoNewTitle => 'Nova foto de progresso';

  @override
  String get photoEditTitle => 'Foto';

  @override
  String get photoCompare => 'Comparar';

  @override
  String get photoCompareNeedsTwo =>
      'Adicione fotos de dois dias diferentes para comparar.';

  @override
  String get photoDelete => 'Excluir foto';

  @override
  String get photoDeleteConfirm =>
      'Excluir esta foto do seu celular? Não dá para desfazer.';

  @override
  String get photoCancel => 'Cancelar';

  @override
  String get photoDeleted => 'Foto excluída';

  @override
  String get photoFailed =>
      'Não foi possível adicionar a foto. Permita o acesso à câmera ou às fotos nos ajustes do celular.';

  @override
  String get healthAppleHealth => 'Apple Health';

  @override
  String get healthConnect => 'Health Connect';

  @override
  String healthSync(String store) {
    return 'Sincronizar com $store';
  }

  @override
  String get healthUnavailable => 'Não disponível neste aparelho.';

  @override
  String get healthNeedsInstall =>
      'Instale ou atualize o Health Connect para usar.';

  @override
  String healthDenied(String store) {
    return 'O acesso não foi concedido. Você pode permitir em $store.';
  }

  @override
  String get wellnessAllow => 'Permitir dados de sono e coração';

  @override
  String get wellnessAllowHint =>
      'Sono, HRV, frequência cardíaca, respiração, SpO₂, temperatura. Só leitura.';

  @override
  String get wellnessDelete => 'Excluir dados de bem-estar';

  @override
  String wellnessDeleteHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dias guardados',
      one: '$count dia guardado',
      zero: 'Nada guardado',
    );
    return '$_temp0';
  }

  @override
  String get wellnessDeleteTitle => 'Excluir dados de bem-estar?';

  @override
  String wellnessDeleteBody(String store) {
    return 'Isto remove todas as noites e check-ins guardados neste celular e, se você sincroniza, também da sua conta. Seus treinos e seu peso corporal ficam. $store mantém os próprios dados.';
  }

  @override
  String hbUse(String store) {
    return 'Usar $store';
  }

  @override
  String hbUseSub(String store) {
    return 'Leia seu peso de $store ou registre aqui';
  }

  @override
  String hbOffer(String store) {
    return 'Tem uma balança ou outro app que salva em $store? Leia de lá seu peso, gordura corporal e massa magra. Eles ficam neste celular.';
  }

  @override
  String hbOn(String store) {
    return 'Peso, gordura corporal e massa magra vêm de $store e ficam neste celular. Um peso registrado aqui prevalece no dia dele.';
  }

  @override
  String hbNothing(String store) {
    return 'Nada veio de $store. Se o seu peso está lá, confira se o Sore Today pode ler: no app Saúde, seu perfil, depois Apps.';
  }

  @override
  String hbNothingAndroid(String store) {
    return 'Nada veio de $store. Se o seu peso está lá, confira se o Sore Today pode ler nas permissões de apps de $store.';
  }

  @override
  String hbNothingSub(String store) {
    return 'Nada em $store ainda. Registre seu peso aqui';
  }

  @override
  String hbFailed(String store) {
    return 'Não foi possível abrir $store';
  }

  @override
  String hbFrom(String store) {
    return '$store';
  }

  @override
  String hbSheetFromStore(String store) {
    return 'Este peso é de $store; altere ou exclua por lá. Um peso salvo aqui toma o lugar dele neste dia.';
  }

  @override
  String hbStop(String store) {
    return 'Parar de ler de $store';
  }

  @override
  String get hbComposition => 'Composição corporal';

  @override
  String get hbBodyFat => 'Gordura corporal';

  @override
  String get hbLeanMass => 'Massa magra';

  @override
  String get hbFatMass => 'Massa gorda';

  @override
  String get hbFatMassHint =>
      'Peso vezes gordura corporal, nos dias que têm os dois.';

  @override
  String hbChangeSince(String change, String day) {
    return '$change desde $day';
  }

  @override
  String hbNoneRecent(String day) {
    return '$day · nada nos últimos 3 meses';
  }

  @override
  String get hbReadAll => 'Ler tudo de novo';

  @override
  String hbReadingNow(String store) {
    return 'Lendo $store…';
  }

  @override
  String get hbReadJustNow => 'Atualizado agora';

  @override
  String get hbReadUnderMinute => 'Última leitura há menos de um minuto';

  @override
  String hbReadMinutesAgo(int minutes) {
    return 'Última leitura há $minutes min';
  }

  @override
  String hbReadHoursAgo(int hours) {
    return 'Última leitura há $hours h';
  }

  @override
  String hbReadOn(String day) {
    return 'Última leitura: $day';
  }

  @override
  String hbReadNothingNew(String store) {
    return 'Nada novo em $store';
  }

  @override
  String hbReadNew(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count leituras novas',
      one: '$count leitura nova',
    );
    return '$_temp0';
  }

  @override
  String hbReadFailed(String store) {
    return 'Não foi possível ler $store agora. Puxe para baixo para tentar de novo.';
  }

  @override
  String get hbSumWeight => 'Peso';

  @override
  String hbSumCount(String name, int count) {
    return '$name $count';
  }

  @override
  String hbSumRange(String name, int count, String from, String to) {
    return '$name $count ($from – $to)';
  }

  @override
  String hbSumLeftOut(int count) {
    return '$count fora por serem improváveis';
  }

  @override
  String hbSumTitle(String store, String parts) {
    return 'Lido de $store: $parts';
  }

  @override
  String get remindGroup => 'Plano e lembretes';

  @override
  String get remindWeekPlanHint => 'Uma rotina para cada dia de treino';

  @override
  String get remindWorkout => 'Lembrete de treino';

  @override
  String get remindWorkoutHint =>
      'Nos dias com treino planejado que ainda não começou';

  @override
  String get remindTime => 'Lembrar às';

  @override
  String get remindDenied =>
      'As notificações do Sore Today estão desativadas. Permita nos ajustes do sistema.';

  @override
  String get remindTitle => 'Hora de treinar';

  @override
  String get remindBody => 'Há um treino planejado para hoje.';

  @override
  String get remindKeepAwake => 'Manter a tela ligada';

  @override
  String get ciRemindTitle => 'Check-in da manhã';

  @override
  String get ciRemindBody => 'Como você se sente hoje? Três perguntas rápidas.';

  @override
  String get ciRemindRow => 'Lembrete de check-in';

  @override
  String ciRemindAt(String time) {
    return 'Lembrar às $time';
  }

  @override
  String get ciRemindHint =>
      'Uma notificação enquanto o check-in de hoje está em aberto.';

  @override
  String get ciRemindNeedsCheckIn =>
      'Funciona enquanto o check-in diário está ativado.';

  @override
  String get remindKeepAwakeHint => 'Com um treino aberto';

  @override
  String get rtFreeWorkout => 'Treino livre';

  @override
  String get rtEmptyWorkoutTitle => 'Adicione seu primeiro exercício';

  @override
  String get rtEmptyWorkoutBody =>
      'Treine o que quiser hoje. Ao terminar, você pode guardar como rotina.';

  @override
  String get rtReorderExercises => 'Reordenar exercícios';

  @override
  String get rtReorder => 'Reordenar';

  @override
  String get rtReorderHint => 'Arraste um exercício para onde quiser.';

  @override
  String get rtDiscardWorkout => 'Descartar treino';

  @override
  String get workoutPause => 'Pausar treino';

  @override
  String get workoutResumeAction => 'Retomar treino';

  @override
  String get workoutPaused => 'Pausado';

  @override
  String get workoutPausedBody =>
      'O relógio do treino e o timer de descanso ficam parados.';

  @override
  String get workoutResume => 'Retomar';

  @override
  String get rtDiscardWorkoutTitle => 'Descartar este treino?';

  @override
  String get rtDiscardWorkoutBody =>
      'Tudo o que foi registrado nele será excluído.';

  @override
  String get rtSaveAsRoutine => 'Salvar como rotina';

  @override
  String get rtRoutineSaved => 'Salvo nas suas rotinas';

  @override
  String get rtUpdateRoutine => 'Atualizar rotina';

  @override
  String get rtUpdateRoutineBody =>
      'Você treinou diferente do que a rotina diz.';

  @override
  String get rtRoutineUpdated => 'Rotina atualizada';

  @override
  String get rtRoutineName => 'Nome da rotina';

  @override
  String get rtRoutineNameHint => 'ex.: Superiores';

  @override
  String get rtSegmentProgram => 'Programa';

  @override
  String get rtSegmentRoutines => 'Rotinas';

  @override
  String get rtNoRoutinesTitle => 'Nenhuma rotina ainda';

  @override
  String get rtNoRoutinesBody =>
      'Uma rotina é um treino que você repete: exercícios com suas séries. Monte a sua ou comece de um modelo.';

  @override
  String get rtNewRoutine => 'Nova rotina';

  @override
  String get rtEditRoutine => 'Editar rotina';

  @override
  String get rtRoutineEmptyBody =>
      'Adicione os exercícios que formam esta rotina.';

  @override
  String get rtRoutinesHint =>
      'Toque em uma rotina para ver · arraste para reordenar';

  @override
  String get rtBrowseTemplates => 'Rotinas prontas';

  @override
  String get rtStart => 'Começar';

  @override
  String get rtStartWorkout => 'Começar treino';

  @override
  String get rtRoutineOptions => 'Opções da rotina';

  @override
  String get rtNewFolder => 'Nova pasta';

  @override
  String get rtFolderName => 'Nome da pasta';

  @override
  String get rtRenameFolder => 'Renomear pasta';

  @override
  String get rtRenameFolderAction => 'Renomear';

  @override
  String get rtDeleteFolder => 'Excluir pasta';

  @override
  String rtDeleteFolderTitle(String name) {
    return 'Excluir $name?';
  }

  @override
  String get rtDeleteFolderBody =>
      'A pasta some; as rotinas dela ficam, fora de qualquer pasta.';

  @override
  String get rtFolderOptions => 'Opções da pasta';

  @override
  String get rtNotInFolder => 'Fora de pastas';

  @override
  String get rtMoveToFolder => 'Mover para pasta';

  @override
  String get rtNoFolder => 'Sem pasta';

  @override
  String rtFolderCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rotinas',
      one: '$count rotina',
      zero: 'Vazia',
    );
    return '$_temp0';
  }

  @override
  String rtCollapseFolder(String name) {
    return 'Recolher $name';
  }

  @override
  String rtExpandFolder(String name) {
    return 'Expandir $name';
  }

  @override
  String get rtFoldersHint =>
      'Toque em uma rotina para ver · arraste rotinas e pastas para reordenar ou mover';

  @override
  String get rtDeleteRoutine => 'Excluir';

  @override
  String rtDeleteRoutineTitle(String name) {
    return 'Excluir $name?';
  }

  @override
  String get rtDeleteRoutineBody =>
      'Os treinos que você fez com ela ficam no histórico.';

  @override
  String get rtRoutineNotFound => 'Esta rotina não está mais aqui.';

  @override
  String rtLastTrained(String date) {
    return 'Último treino: $date';
  }

  @override
  String get rtAddToRoutines => 'Adicionar às minhas rotinas';

  @override
  String get rtAddToPrograms => 'Adicionar aos meus programas';

  @override
  String rtRoutineAdded(String name) {
    return 'Adicionado às suas rotinas: $name';
  }

  @override
  String rtProgramStarted(String name) {
    return 'Seu programa agora é $name';
  }

  @override
  String rtDayCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dias',
      one: '$count dia',
    );
    return '$_temp0';
  }

  @override
  String get rtStartEmptyWorkout => 'Começar treino vazio';

  @override
  String get rtTodayTitle => 'Vamos treinar?';

  @override
  String get rtMyRoutines => 'Minhas rotinas';

  @override
  String get rtAllRoutines => 'Todas as rotinas';

  @override
  String get rtWorkoutInProgress => 'Treino em andamento';

  @override
  String get rtOtherWorkout => 'Outro treino';

  @override
  String get rtOtherWorkoutBody =>
      'Treine outra coisa hoje. Seu programa fica onde está.';

  @override
  String get rtOpenWorkoutTitle => 'Há um treino em andamento';

  @override
  String rtOpenWorkoutBody(String name) {
    return '$name ainda não terminou.';
  }

  @override
  String get rtFinishAndStartNew => 'Finalizar e começar outro';

  @override
  String get rtContinueWorkout => 'Continuar treino';

  @override
  String get leaveWorkoutTitle => 'Sair deste treino?';

  @override
  String get leaveWorkoutBody =>
      'Ele continua rodando até você finalizar ou descartar.';

  @override
  String get keepWorkoutRunning => 'Manter treino rodando';

  @override
  String get workoutInProgressResume => 'Retomar';

  @override
  String get workoutPausedBarTitle => 'Treino pausado';

  @override
  String get workoutPausedBarOpen => 'Abrir';

  @override
  String get workoutInProgressBarHint => 'Abrir o treino em andamento';

  @override
  String rtPausedBodyPlain(String day) {
    return 'Seu lugar está guardado: $day é o próximo quando você voltar.';
  }

  @override
  String get editProgramTitle => 'Editar programa';

  @override
  String get editDayTitle => 'Editar dia';

  @override
  String get editEdit => 'Editar';

  @override
  String get editClose => 'Fechar';

  @override
  String get editDone => 'Pronto';

  @override
  String get editAdd => 'Adicionar';

  @override
  String get editCreate => 'Criar';

  @override
  String get editSaved => 'Programa salvo';

  @override
  String get editFewer => 'Menos';

  @override
  String get editMore => 'Mais';

  @override
  String get editDragHandle => 'Arraste para reordenar';

  @override
  String get editDuplicate => 'Duplicar';

  @override
  String editCopyName(String name) {
    return '$name (cópia)';
  }

  @override
  String get editDiscard => 'Descartar';

  @override
  String get editDiscardTitle => 'Descartar suas alterações?';

  @override
  String get editDiscardBody => 'O que você alterou aqui não foi salvo.';

  @override
  String get unsavedTitle => 'Salvar suas alterações?';

  @override
  String get unsavedKeepEditing => 'Continuar editando';

  @override
  String get editCannotSave =>
      'Ainda não dá para salvar. Confira os nomes do programa e dos dias dele.';

  @override
  String get editNameRequired => 'Dê um nome.';

  @override
  String get editProblemProgramName => 'O programa precisa de um nome';

  @override
  String get editProblemDayName => 'Todo dia precisa de um nome';

  @override
  String get editProblemNoDays => 'Adicione pelo menos um dia';

  @override
  String get editDayName => 'Nome do dia';

  @override
  String get editExtraSets => 'Séries extras permitidas';

  @override
  String get editDayHint =>
      'Toque para ver as séries · segure ou arraste para reordenar · deslize para remover';

  @override
  String get editDayEmptyTitle => 'Nenhum exercício ainda';

  @override
  String get editDayEmptyBody =>
      'Até você adicionar um, este é um dia de descanso.';

  @override
  String get editAddExercise => 'Adicionar exercício';

  @override
  String get editExerciseOptions => 'Opções do exercício';

  @override
  String get editSets => 'Editar séries';

  @override
  String get editReplaceExercise => 'Trocar exercício';

  @override
  String get editSupersetWithNext => 'Superset com o próximo';

  @override
  String get editLeaveSuperset => 'Tirar do superset';

  @override
  String get editSupersetOptions => 'Opções do superset';

  @override
  String get editSupersetAdd => 'Adicionar exercício ao superset';

  @override
  String get editSupersetUnlink => 'Desvincular';

  @override
  String get editSupersetRemove => 'Remover superset';

  @override
  String get editSupersetRemoved => 'Superset removido.';

  @override
  String get editSupersetHelp =>
      'Uma série de cada exercício em sequência é uma rodada; depois vem o descanso.';

  @override
  String get editRounds => 'Rodadas';

  @override
  String get editRoundRest => 'Descanso após cada rodada';

  @override
  String editRoundNumber(int number) {
    return 'Rodada $number';
  }

  @override
  String get editAddRound => 'Adicionar rodada';

  @override
  String get editRemoveRound => 'Remover rodada';

  @override
  String editSupersetRounds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rodadas',
      one: '$count rodada',
    );
    return '$_temp0';
  }

  @override
  String editSupersetRest(String rest) {
    return 'descanso $rest após cada rodada';
  }

  @override
  String get editRemoveExercise => 'Remover';

  @override
  String editExerciseRemoved(String name) {
    return 'Removido: $name';
  }

  @override
  String get editWarmups => 'Séries de aquecimento';

  @override
  String get editAllSets => 'Todas as séries';

  @override
  String get editAddSet => 'Adicionar série';

  @override
  String get editRemoveSet => 'Remover série';

  @override
  String get editRepsHint => 'Reps, ex.: 8-12';

  @override
  String get editTimeHint => 'Tempo, ex.: 30 s';

  @override
  String get editTextHint => 'Alvo';

  @override
  String get editRirTooltip => 'Alvo de esforço (RIR)';

  @override
  String get editRirNone => 'Sem RIR';

  @override
  String get editRirNoneLong => 'Sem alvo de RIR';

  @override
  String get editRirFailure => 'RIR 0 · até a falha';

  @override
  String get editRestTooltip => 'Descanso após a série';

  @override
  String get editRestNone => 'Descanso não definido';

  @override
  String get editIntensityHint =>
      'Adicionado após a última série de trabalho: drop sets, parciais, myo-reps, isometrias.';

  @override
  String get editFieldTarget => 'Alvo';

  @override
  String get editPercentAdd => 'Carga em % de 1RM';

  @override
  String get editPercentField => '% de 1RM';

  @override
  String get editPercentHint => '75-80';

  @override
  String get editPercentMaxOf => '1RM de';

  @override
  String get editPercentMaxAnother => 'Outro exercício';

  @override
  String editPercentMaxKnown(String weight) {
    return '≈ $weight dos seus últimos 4 meses';
  }

  @override
  String get editPercentMaxUnknown =>
      'Ainda desconhecido: nenhuma série recente de até 12 reps';

  @override
  String get editPercentMaxBodyweight =>
      'Exercício com peso corporal: nenhum peso é calculado';

  @override
  String get editFieldLoad => 'Carga';

  @override
  String get editFieldLoadHint => '-25%';

  @override
  String get editFieldRange => 'Amplitude de movimento';

  @override
  String get editFieldRangeHint => 'ex.: metade alongada';

  @override
  String get editFieldSeconds => 'Segundos';

  @override
  String get editFieldPosition => 'Posição';

  @override
  String get editFieldPositionHint => 'ex.: alongada';

  @override
  String get editFieldTechnique => 'Técnica';

  @override
  String get editFieldTechniqueHint => 'ex.: rest-pause';

  @override
  String get editNotes => 'Notas';

  @override
  String get editRestNote => 'Descanso em palavras';

  @override
  String get editRestNoteHint => 'ex.: 2–3 min';

  @override
  String get editSlotNote => 'Nota deste exercício';

  @override
  String get editSlotNoteHint => 'Uma dica para este exercício neste dia';

  @override
  String get editReachTitle => 'Esta alteração vale para quais semanas?';

  @override
  String editReachThisWeek(int week) {
    return 'Só a semana $week';
  }

  @override
  String get editReachThisWeekHint =>
      'Todas as outras semanas ficam como estão.';

  @override
  String editReachFromThisWeek(int week) {
    return 'Da semana $week em diante';
  }

  @override
  String editReachFromThisWeekHint(int week, int last) {
    return 'Semanas $week–$last. As anteriores ficam como estão.';
  }

  @override
  String get editReachEveryWeek => 'Todas as semanas';

  @override
  String editReachEveryWeekHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Todas as $count semanas, inclusive as já treinadas.',
      one: 'O programa inteiro.',
    );
    return '$_temp0';
  }

  @override
  String get editReachCycleNote =>
      'Um novo ciclo repete o programa semana a semana do jeito que você deixar aqui.';

  @override
  String get editProgramName => 'Nome do programa';

  @override
  String get editProgramNameHint => 'ex.: Superior / Inferior';

  @override
  String get editProgramSummary => 'Resumo';

  @override
  String get editProgramSummaryHint => 'Uma ou duas linhas sobre o programa';

  @override
  String get editProgramDescription => 'Descrição';

  @override
  String get editProgramDescriptionHint => 'Como seguir, como progredir';

  @override
  String get editDays => 'Dias';

  @override
  String editDaysOfWeek(int week) {
    return 'Os dias como estão na semana $week. Um toque abre os exercícios.';
  }

  @override
  String get editNoDays => 'Nenhum dia ainda. Adicione o primeiro.';

  @override
  String get editAddDay => 'Adicionar dia';

  @override
  String get editDayOptions => 'Opções do dia';

  @override
  String get editDayExercises => 'Editar exercícios';

  @override
  String get editDayKept =>
      'Este dia tem treinos registrados, por isso fica. Tire os exercícios dele para virar um dia de descanso.';

  @override
  String get editRemoveDay => 'Remover dia';

  @override
  String editDayRemoved(String name) {
    return 'Removido: $name';
  }

  @override
  String get editPickWeek => 'Mostrar outra semana';

  @override
  String get editPlanByWeeks => 'Planejar por semanas';

  @override
  String get editPlanByWeeksBody =>
      'Para um plano que muda de semana a semana: blocos, deloads, progressão. Sem semanas, é um simples conjunto de rotinas.';

  @override
  String get editAddWeeks => 'Adicionar semanas';

  @override
  String get editAddWeek => 'Adicionar semana';

  @override
  String get editWeeksCount => 'Semanas';

  @override
  String get editDaysCount => 'Dias';

  @override
  String get editBlockName => 'Nome do bloco';

  @override
  String get editBlockNameHint => 'ex.: Base, Deload';

  @override
  String editWholeBlock(int first, int last) {
    return 'Renomear o bloco inteiro (semanas $first–$last)';
  }

  @override
  String get editWeekNote => 'Nota da semana';

  @override
  String get editWeekNoteHint => 'O foco desta semana';

  @override
  String get editRemoveWeek => 'Remover semana';

  @override
  String get editWeekLocked =>
      'As semanas já treinadas neste ciclo mantêm o lugar, para o registro continuar na semana certa.';

  @override
  String editWeekDuplicated(int week, int copy) {
    return 'Semana $week copiada como semana $copy';
  }

  @override
  String editWeekRemoved(int week) {
    return 'Semana $week removida';
  }

  @override
  String get editNoSchedule =>
      'Sem dias fixos: os dias são treinados na ordem, sempre que você treinar.';

  @override
  String get editSetSchedule => 'Planejar os dias da semana';

  @override
  String get editRemoveSchedule => 'Remover a agenda';

  @override
  String editScheduleDay(String weekday) {
    return 'O que treinar: $weekday';
  }

  @override
  String get editReset => 'Voltar à versão importada';

  @override
  String get editResetTitle => 'Redefinir o programa?';

  @override
  String get editResetBody =>
      'O plano volta a ser como foi importado. Seu registro fica. Nada é gravado até você salvar.';

  @override
  String get editResetConfirm => 'Redefinir';

  @override
  String get editNewProgram => 'Novo programa';

  @override
  String get dayPlanned => 'Planejado';

  @override
  String exerciseCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count exercícios',
      one: '$count exercício',
    );
    return '$_temp0';
  }

  @override
  String aboutMinutes(int minutes) {
    return '≈ $minutes min';
  }

  @override
  String restSeconds(int seconds) {
    return '$seconds s';
  }

  @override
  String restMinutes(String minutes) {
    return '$minutes min';
  }

  @override
  String durationMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String durationHours(int hours, String minutes) {
    return '$hours h $minutes min';
  }

  @override
  String get warmupEmptyBar => 'barra vazia';

  @override
  String get intensityLight => 'leve';

  @override
  String get intensityModerate => 'moderado';

  @override
  String get intensityHeavy => 'pesado';

  @override
  String tempoLabel(String tempo) {
    return 'cadência $tempo';
  }

  @override
  String get extraSetsAllowed => 'séries extras permitidas';

  @override
  String planRest(String rest) {
    return 'descanso $rest';
  }

  @override
  String get viewPlan => 'Ver plano';

  @override
  String pausedSince(String date) {
    return 'Desde $date';
  }

  @override
  String pausedBody(String unit, String day, int week) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'ciclo',
      'other': 'semana',
    });
    return 'Seu lugar está guardado: $day, $_temp0 $week, é o próximo quando você voltar.';
  }

  @override
  String pausedBodyDone(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Esta execução',
      'other': 'Este ciclo',
    });
    String _temp1 = intl.Intl.selectLogic(unit, {
      'cycle': 'a próxima',
      'other': 'o próximo',
    });
    return '$_temp0 terminou. Retome o programa para começar $_temp1.';
  }

  @override
  String get resumeProgram => 'Retomar programa';

  @override
  String cycleLabel(String unit, int cycle) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Execução',
      'other': 'Ciclo',
    });
    return '$_temp0 $cycle';
  }

  @override
  String cycleDoneSummary(String unit, int done, int total) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'a próxima execução',
      'other': 'o próximo ciclo',
    });
    return '$done de $total treinos feitos. Comece $_temp0 para fazer o programa de novo; o que você terminou fica no histórico.';
  }

  @override
  String startCycle(String unit, int cycle) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'execução',
      'other': 'ciclo',
    });
    return 'Começar $_temp0 $cycle';
  }

  @override
  String lookBack(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'a execução',
      'other': 'o ciclo',
    });
    return 'Rever $_temp0';
  }

  @override
  String get planOfTheDay => 'Plano do dia';

  @override
  String moreExercises(int count) {
    return 'e mais $count';
  }

  @override
  String get thisWeek => 'Esta semana';

  @override
  String workoutsOf(int done, int total) {
    return '$done/$total';
  }

  @override
  String dayNumber(int number) {
    return 'Dia $number';
  }

  @override
  String weekNote(String unit, int week) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'ciclo',
      'other': 'semana',
    });
    return 'Nota: $_temp0 $week';
  }

  @override
  String get lastWorkout => 'Último treino';

  @override
  String get dayToday => 'hoje';

  @override
  String get dayYesterday => 'ontem';

  @override
  String daysAgo(int days) {
    return 'há $days dias';
  }

  @override
  String programAdded(String program) {
    return 'Adicionado aos seus programas: $program';
  }

  @override
  String get obSkipSetup => 'Pular configuração';

  @override
  String get obSkip => 'Pular';

  @override
  String get obBack => 'Voltar';

  @override
  String get obContinue => 'Continuar';

  @override
  String obProgress(int step, int total) {
    return 'Etapa $step de $total';
  }

  @override
  String get obWelcomeTitle => 'Este é o Sore Today';

  @override
  String get obWelcomeBody =>
      'Seu treino, tudo em um só lugar. Veja o que dá para fazer:';

  @override
  String get obWelcomeProgram => 'Seguir um programa';

  @override
  String get obWelcomeProgramHint =>
      'Semana a semana, com séries, reps e esforço planejados para você.';

  @override
  String get obWelcomeRoutines => 'Montar suas rotinas';

  @override
  String get obWelcomeRoutinesHint =>
      'Salve os treinos de que você gosta e comece com um toque.';

  @override
  String get obWelcomeSmart => 'Receber um treino inteligente';

  @override
  String get obWelcomeSmartHint =>
      'Feito para a academia em que você está e os músculos descansados.';

  @override
  String get obWelcomeProgress => 'Acompanhar seu progresso';

  @override
  String get obWelcomeProgressHint =>
      'Cada série e recorde, e como você fica mais forte.';

  @override
  String get obWelcomeStart => 'Vamos configurar';

  @override
  String get obWelcomeTime =>
      'Leva cerca de um minuto. Você pode mudar tudo depois.';

  @override
  String get obGoalTitle => 'Qual é o seu objetivo principal?';

  @override
  String get obGoalHint => 'Ajuda a sugerir os programas e treinos certos.';

  @override
  String get obGoalLoseFat => 'Perder gordura';

  @override
  String get obGoalLoseFatHint =>
      'Treine com regularidade e mantenha a força enquanto seca.';

  @override
  String get obGoalGeneral => 'Condicionamento geral';

  @override
  String get obGoalGeneralHint =>
      'Ter disposição, se mover bem e manter a saúde.';

  @override
  String get obGoalMuscle => 'Ganhar massa';

  @override
  String get obGoalMuscleHint =>
      'Faça os músculos crescerem com volume de treino suficiente.';

  @override
  String get obGoalStrength => 'Ficar mais forte';

  @override
  String get obGoalStrengthHint =>
      'Levante mais peso nos exercícios principais.';

  @override
  String get obExpTitle => 'Há quanto tempo você faz musculação?';

  @override
  String get obExpHint => 'Para as sugestões começarem no nível certo.';

  @override
  String get obExpBeginner => 'Estou começando';

  @override
  String get obExpBeginnerHint => 'Menos de um ano, ou a partir de hoje.';

  @override
  String get obExpIntermediate => 'Há algum tempo';

  @override
  String get obExpIntermediateHint => 'De um a três anos de treino regular.';

  @override
  String get obExpAdvanced => 'Há muitos anos';

  @override
  String get obExpAdvancedHint =>
      'Mais de três anos, e você conhece seus números.';

  @override
  String get obDaysTitle => 'Quantos dias por semana você pode treinar?';

  @override
  String get obDaysHint =>
      'Seja realista: aparecer vale mais que um plano perfeito.';

  @override
  String obDaysCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dias por semana',
      one: '$count dia por semana',
    );
    return '$_temp0';
  }

  @override
  String get obDays2Hint => 'Corpo inteiro, duas vezes por semana';

  @override
  String get obDays3Hint => 'Um ponto de partida clássico';

  @override
  String get obDays4Hint => 'Superiores e inferiores, duas vezes cada';

  @override
  String get obDays5Hint => 'Mais tempo para cada músculo';

  @override
  String get obDays6Hint => 'Para quem leva muito a sério';

  @override
  String get obPlaceTitle => 'Onde você treina?';

  @override
  String get obPlaceHint =>
      'Configuramos sua academia para você ver só os exercícios que dá para fazer lá.';

  @override
  String get obPlaceCommercial => 'Academia comercial';

  @override
  String get obPlaceCommercialHint => 'Barras, máquinas, polias e halteres.';

  @override
  String get obPlaceHome => 'Academia em casa';

  @override
  String get obPlaceHomeHint => 'Halteres, um banco, elásticos e barra fixa.';

  @override
  String get obPlaceHotel => 'Hotel ou viagem';

  @override
  String get obPlaceHotelHint =>
      'Uma academia pequena com halteres e um banco.';

  @override
  String get obPlaceBodyweight => 'Só peso corporal';

  @override
  String get obPlaceBodyweightHint => 'Sem nenhum equipamento.';

  @override
  String get obPlaceFooter =>
      'Você pode mudar o equipamento quando quiser em Ajustes → Academias.';

  @override
  String get obGymNameCommercial => 'Minha academia';

  @override
  String get obGymNameHome => 'Academia em casa';

  @override
  String get obGymNameHotel => 'Academia do hotel';

  @override
  String get obGymNameBodyweight => 'Peso corporal';

  @override
  String get obHistoryTitle => 'Traga seu histórico';

  @override
  String get obHistoryHint =>
      'Vem de outro app? Traga seus treinos e mantenha seus recordes e seu progresso.';

  @override
  String get srcHevyHow =>
      'No Hevy, vá em Profile → Settings → Export & Import Data → Export Workouts e salve o arquivo CSV em Arquivos.';

  @override
  String get srcStrongHow =>
      'No Strong, vá em Profile → Settings → Export Strong Data e salve o arquivo CSV em Arquivos.';

  @override
  String get srcFitNotesHow =>
      'No FitNotes, vá em Settings → Spreadsheet Export, exporte seus treinos como CSV e salve o arquivo em Arquivos.';

  @override
  String get srcFitbodHow =>
      'No Fitbod, vá em Settings → Export Workout Data e salve o arquivo CSV em Arquivos.';

  @override
  String get srcSoreToday => 'SoreToday (app antigo)';

  @override
  String get srcSoreTodayHow =>
      'No app SoreToday antigo, vá em Settings → Export progress e salve o arquivo. Ele traz seu programa, registro e notas.';

  @override
  String get srcSoreTodayCsvHow =>
      'No Sore Today, vá em Ajustes → Exportar CSV e salve o arquivo. Escolha workouts.csv (descompacte a exportação antes se ela veio como .zip).';

  @override
  String get srcChooseFile => 'Escolher arquivo de exportação';

  @override
  String get srcFresh => 'Vou começar do zero';

  @override
  String get srcFreshHint =>
      'Nada para trazer. Seu registro começa com o primeiro treino.';

  @override
  String srcImportedTitle(String app) {
    return 'Importado de $app';
  }

  @override
  String srcImportedWorkouts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count treinos',
      one: '$count treino',
    );
    return '$_temp0';
  }

  @override
  String srcImportedExercises(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count exercícios novos',
      one: '$count exercício novo',
    );
    return '$_temp0';
  }

  @override
  String srcImportedSets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count séries',
      one: '$count série',
    );
    return '$_temp0';
  }

  @override
  String get srcScreenTitle => 'Importar de outro app';

  @override
  String get srcScreenHint =>
      'Escolha o app onde estão seus treinos. Nada é salvo até você conferir o que vai entrar.';

  @override
  String get obStartTitle => 'Como você quer começar?';

  @override
  String get obStartHint =>
      'Escolha uma opção. As outras ficam a um toque na tela Hoje.';

  @override
  String get obStartProgram => 'Seguir um programa pronto';

  @override
  String get obStartProgramHint =>
      'Escolha um plano testado e o app diz o que fazer a cada dia.';

  @override
  String get obStartSmart => 'Receber um treino inteligente';

  @override
  String get obStartSmartHint =>
      'Um treino novo a cada dia, montado com base na sua academia, objetivo e recuperação.';

  @override
  String get obStartRoutine => 'Montar minha própria rotina';

  @override
  String get obStartRoutineHint =>
      'Escolha seus exercícios e salve como rotina.';

  @override
  String get obStartWorkout => 'Só começar um treino';

  @override
  String get obStartWorkoutHint =>
      'Comece vazio e adicione exercícios no caminho.';

  @override
  String get todayMorning => 'Bom dia';

  @override
  String get todayAfternoon => 'Boa tarde';

  @override
  String get todayEvening => 'Boa noite';

  @override
  String get todayStatusNew => 'Vamos ao seu primeiro treino.';

  @override
  String get todayStatusDone => 'Bom trabalho hoje. Descanse bem.';

  @override
  String get todayStartTitle => 'Começar um treino';

  @override
  String get todayStartBody =>
      'Comece vazio e adicione exercícios no caminho, ou comece uma das suas rotinas abaixo.';

  @override
  String get gsTitle => 'Primeiros passos';

  @override
  String gsProgress(int done, int total) {
    return '$done de $total feitos';
  }

  @override
  String get gsHide => 'Ocultar';

  @override
  String get gsGym => 'Configure sua academia';

  @override
  String get gsGymHint => 'Veja só os exercícios que dá para fazer lá.';

  @override
  String get gsPlan => 'Escolha um programa ou crie uma rotina';

  @override
  String get gsPlanHint => 'Tenha um plano pronto para começar com um toque.';

  @override
  String get gsImport => 'Importe seu histórico';

  @override
  String get gsImportHint => 'Do Hevy, Strong, FitNotes, Fitbod ou SoreToday.';

  @override
  String get gsWorkout => 'Registre seu primeiro treino';

  @override
  String get gsWorkoutHint => 'Comece agora; adicione exercícios no caminho.';

  @override
  String get gsDone => 'Feito';

  @override
  String get rtEmptyTitle => 'O que é uma rotina?';

  @override
  String get rtEmptyBody =>
      'Um treino que você salva: seus exercícios e séries, prontos para começar com um toque.';

  @override
  String get rtCreateRoutine => 'Criar rotina';

  @override
  String get settingsSetupAgain => 'Refazer a configuração';

  @override
  String get settingsSetupAgainHint =>
      'Objetivo, academia e histórico, como na primeira vez';

  @override
  String get dayNotFound => 'Este dia não faz parte do programa.';

  @override
  String get restDayBody =>
      'Dia de descanso. Nada para treinar; a recuperação faz parte do plano.';

  @override
  String finishedOn(String date) {
    return 'Terminado: $date';
  }

  @override
  String startedOn(String date) {
    return 'Início: $date';
  }

  @override
  String setsLoggedTotal(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count séries registradas',
      one: '$count série registrada',
    );
    return '$_temp0';
  }

  @override
  String get viewInHistory => 'ver no histórico';

  @override
  String setsLogged(int logged, int planned) {
    return '$logged/$planned séries';
  }

  @override
  String supersetLabel(String group) {
    return 'Superset $group';
  }

  @override
  String get workingSets => 'Séries de trabalho';

  @override
  String get intensitySets => 'Séries de intensidade';

  @override
  String get trainThisNext => 'Treinar este dia a seguir';

  @override
  String get resumeToTrainTitle => 'O programa está pausado';

  @override
  String get resumeToTrainBody => 'Começar este treino retoma o programa.';

  @override
  String get resumeAndStart => 'Retomar e começar';

  @override
  String get actionCancel => 'Cancelar';

  @override
  String get aboutProgram => 'Sobre o programa';

  @override
  String get aboutRoutines => 'Sobre as rotinas';

  @override
  String programVersion(String version) {
    return 'v$version';
  }

  @override
  String cycleProgress(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'da execução',
      'other': 'do ciclo',
    });
    return 'Progresso $_temp0';
  }

  @override
  String get intensityTechniques => 'Técnicas de intensidade';

  @override
  String get weeklySchedule => 'Agenda semanal';

  @override
  String weeksTitle(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Ciclos',
      'other': 'Semanas',
    });
    return '$_temp0';
  }

  @override
  String get currentWeek => 'Atual';

  @override
  String get manageProgram => 'Gerenciar programa';

  @override
  String get pauseProgram => 'Pausar programa';

  @override
  String get pauseProgramHint =>
      'Para uma pausa ou treinos fora do programa. Seu lugar fica guardado.';

  @override
  String get resumeProgramHint => 'Continue de onde você pausou.';

  @override
  String startCycleHint(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'do ciclo',
      'other': 'da semana',
    });
    String _temp1 = intl.Intl.selectLogic(unit, {
      'cycle': 'Esta execução',
      'other': 'Este ciclo',
    });
    return 'Repete o programa a partir $_temp0 1. $_temp1 fica no seu histórico.';
  }

  @override
  String restartCycle(String unit, int cycle) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'execução',
      'other': 'ciclo',
    });
    return 'Reiniciar $_temp0 $cycle';
  }

  @override
  String restartCycleHint(String unit, int count) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'desta execução',
      'other': 'deste ciclo',
    });
    String _temp1 = intl.Intl.selectLogic(unit, {
      'cycle': 'desta execução',
      'other': 'deste ciclo',
    });
    String _temp2 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Exclui os $count treinos $_temp0 e começa de novo.',
      one: 'Exclui o único treino $_temp1 e começa de novo.',
    );
    return '$_temp2';
  }

  @override
  String restartCycleNothing(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'nesta execução',
      'other': 'neste ciclo',
    });
    return 'Nada registrado $_temp0 ainda.';
  }

  @override
  String get programLibrary => 'Programas';

  @override
  String get programLibraryHint => 'Mude para outro programa ou importe um.';

  @override
  String nextCycleTitle(String unit, int cycle) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'execução',
      'other': 'ciclo',
    });
    return 'Começar $_temp0 $cycle?';
  }

  @override
  String nextCycleBody(String unit, int cycle) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'do ciclo',
      'other': 'da semana',
    });
    String _temp1 = intl.Intl.selectLogic(unit, {
      'cycle': 'na execução',
      'other': 'no ciclo',
    });
    return 'O programa recomeça $_temp0 1. Tudo o que você registrou $_temp1 $cycle fica no seu histórico.';
  }

  @override
  String get nextCycleConfirm => 'Começar';

  @override
  String restartCycleTitle(String unit, int cycle) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'execução',
      'other': 'ciclo',
    });
    return 'Reiniciar $_temp0 $cycle?';
  }

  @override
  String restartCycleBody(String unit, int count) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'desta execução',
      'other': 'deste ciclo',
    });
    String _temp1 = intl.Intl.selectLogic(unit, {
      'cycle': 'desta execução',
      'other': 'deste ciclo',
    });
    String _temp2 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Todos os $count treinos $_temp0 são excluídos com todas as séries registradas neles.',
      one:
          'O único treino $_temp1 é excluído com todas as séries registradas nele.',
    );
    String _temp3 = intl.Intl.selectLogic(unit, {
      'cycle': 'Outras execuções',
      'other': 'Outros ciclos',
    });
    return '$_temp2 $_temp3 e suas notas ficam. Não dá para desfazer.';
  }

  @override
  String get restartCycleConfirm => 'Excluir e reiniciar';

  @override
  String get noProgramTitle => 'Nenhum programa ainda';

  @override
  String get noProgramBody =>
      'Um programa planeja seu treino semana a semana: quais dias, quais exercícios, quantas séries e com que esforço. Escolha um pronto e o app diz o que fazer a cada dia.';

  @override
  String get noProgramBrowse => 'Ver programas';

  @override
  String get importProgram => 'Importar de arquivo';

  @override
  String get libraryEmpty =>
      'Nenhum programa neste aparelho ainda. Importe um arquivo de programa ou uma exportação do SoreToday.';

  @override
  String get importNotAProgram =>
      'Este arquivo não é um programa nem uma exportação do SoreToday.';

  @override
  String get programActive => 'Ativo';

  @override
  String get programOptions => 'Opções do programa';

  @override
  String get useProgram => 'Usar este programa';

  @override
  String get deleteProgram => 'Excluir programa';

  @override
  String switchProgramTitle(String program) {
    return 'Mudar para $program?';
  }

  @override
  String switchProgramBody(String current) {
    return '$current mantém o ciclo e o registro, então você pode voltar quando quiser.';
  }

  @override
  String get switchProgramBodyFirst =>
      'Ele passa a ser o programa que você segue.';

  @override
  String get switchProgramConfirm => 'Mudar';

  @override
  String deleteProgramTitle(String program) {
    return 'Excluir $program?';
  }

  @override
  String get deleteProgramBody => 'O programa é removido deste aparelho.';

  @override
  String deleteProgramBodyLogged(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Os $count treinos que você fez nele ficam',
      one: 'O único treino que você fez nele fica',
    );
    return 'O programa e suas alterações no plano são removidos. $_temp0 no seu histórico.';
  }

  @override
  String get deleteProgramConfirm => 'Excluir';

  @override
  String weekCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count semanas',
      one: '$count semana',
    );
    return '$_temp0';
  }

  @override
  String cycleCount(int count, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ciclos',
      one: '$count ciclo',
    );
    return '$_temp0 de $days dias';
  }

  @override
  String trainingDayCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dias de treino',
      one: '$count dia de treino',
    );
    return '$_temp0';
  }

  @override
  String trainingDayRange(int fewest, int most) {
    return '$fewest–$most dias de treino';
  }

  @override
  String workoutCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count treinos',
      one: '$count treino',
    );
    return '$_temp0';
  }

  @override
  String runPosition(int cycle, int week, int weeks) {
    return 'Ciclo $cycle · Semana $week de $weeks';
  }

  @override
  String weekTitle(int week) {
    return 'Semana $week';
  }

  @override
  String get programPaused => 'Programa pausado';

  @override
  String get restDay => 'Dia de descanso';

  @override
  String get startWorkout => 'Começar treino';

  @override
  String get continueWorkout => 'Continuar treino';

  @override
  String get openWorkout => 'Abrir treino';

  @override
  String get upNext => 'A seguir';

  @override
  String get dayDone => 'Feito';

  @override
  String get dayInProgress => 'Em andamento';

  @override
  String cycleDoneTitle(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Execução terminada',
      'other': 'Ciclo terminado',
    });
    return '$_temp0';
  }

  @override
  String get importing => 'Importando…';

  @override
  String get importNotAnExport =>
      'Este arquivo não é uma exportação do SoreToday.';

  @override
  String get importFailed => 'A importação não deu certo. Nada foi alterado.';

  @override
  String importDone(String program, int workouts, int sets, int notes) {
    return 'Importado de $program: $workouts treinos, $sets séries, $notes notas';
  }

  @override
  String get loadFailed => 'Algo deu errado ao carregar seus dados.';

  @override
  String get retry => 'Tentar de novo';

  @override
  String get plateChangeSettings => 'Mudar barras e anilhas';

  @override
  String get settingsDataResultRoutines => 'Rotinas';

  @override
  String get settingsDataResultGyms => 'Academias';

  @override
  String warmupCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count aquecimentos',
      one: '$count aquecimento',
    );
    return '$_temp0';
  }

  @override
  String setsTimesReps(int count, String reps) {
    return '$count × $reps';
  }

  @override
  String setCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count séries',
      one: '$count série',
    );
    return '$_temp0';
  }

  @override
  String rirTarget(String rir) {
    return 'RIR $rir';
  }

  @override
  String get setTypeWarmup => 'Aquecimento';

  @override
  String get setTypeDrop => 'Drop set';

  @override
  String get setTypePartial => 'Parciais';

  @override
  String get setTypeHold => 'Isometria';

  @override
  String get setTypeMyoRep => 'Myo-reps';

  @override
  String get setTypeExtension => 'Extensão';

  @override
  String ruleTipUp(String step, int reps) {
    return '+$step: todas as séries com $reps';
  }

  @override
  String ruleTipDoubleUp(String step, int reps) {
    return '+$step: última série com $reps reps';
  }

  @override
  String get ruleTipClimb => 'mesmo peso, uma rep a mais';

  @override
  String ruleTipHold(int misses, int limit) {
    return 'faltaram reps, de novo ($misses de $limit)';
  }

  @override
  String ruleTipReset(int misses) {
    String _temp0 = intl.Intl.pluralLogic(
      misses,
      locale: localeName,
      other: '$misses falhas seguidas',
      one: 'faltaram reps',
    );
    return 'recuo de −10%: $_temp0';
  }

  @override
  String ruleTipRepsUp(int reps) {
    return '+1 rep: todas as séries com $reps';
  }

  @override
  String ruleTipRepsHold(int reps) {
    return 'de novo, todas as séries até $reps';
  }

  @override
  String ruleTipTimeUp(int seconds) {
    return '+$seconds s: todas as séries sustentadas';
  }

  @override
  String get ruleTipTimeHold => 'uma série ficou curta, de novo';

  @override
  String ruleTipTimeReset(int misses) {
    return 'recuo de −10%: $misses curtas seguidas';
  }

  @override
  String ruleRepsTarget(int reps) {
    return '$reps reps';
  }

  @override
  String get ruleLabel => 'Progressão';

  @override
  String get ruleSheetTitle => 'Regra de progressão';

  @override
  String get ruleRoutineHint =>
      'Para todos os exercícios daqui; cada um pode seguir a própria.';

  @override
  String get ruleNone => 'Dicas clássicas';

  @override
  String get ruleNoneHelp =>
      'Dicas em cada série: próximo peso e reps a partir das suas melhores séries, como no SoreToday.';

  @override
  String get ruleLinear => 'Linear';

  @override
  String get ruleLinearHelp =>
      'Todas as séries no alvo: um passo mais pesado na próxima.';

  @override
  String get ruleDouble => 'Progressão dupla';

  @override
  String get ruleDoubleHelp =>
      'Suba na faixa de reps, depois aumente o peso e volte ao início da faixa.';

  @override
  String get ruleGreyskull => 'Greyskull LP';

  @override
  String get ruleGreyskullHelp =>
      'Última série no máximo; 10+ reps valem passo duplo, uma falha −10%.';

  @override
  String get ruleTime => 'Aumentar tempo';

  @override
  String get ruleTimeHelp =>
      'Todas as séries sustentadas o tempo todo: 5 s a mais na próxima.';

  @override
  String ruleInheritRoutine(String rule) {
    return 'Como na rotina: $rule';
  }

  @override
  String ruleInheritDay(String rule) {
    return 'Como no dia: $rule';
  }

  @override
  String get ruleInheritHelp =>
      'Segue a regra definida para todos os exercícios.';

  @override
  String get ormTitle => '1RM estimado';

  @override
  String ormFrom(String weight, int reps, String date) {
    return 'de $weight × $reps · $date';
  }

  @override
  String get ormNone => 'Nenhuma série de até 12 reps ainda.';

  @override
  String get ormCap => 'Sem estimativa acima de 12 reps.';

  @override
  String get ormCalculator => 'Calculadora';

  @override
  String ormWeight(String unit) {
    return 'Peso ($unit)';
  }

  @override
  String get ormReps => 'Reps';

  @override
  String ormResult(String weight) {
    return '1RM ≈ $weight';
  }

  @override
  String get ormTable => 'Cargas para 1 a 12 reps';

  @override
  String ormRepsShort(int reps) {
    return '$reps×';
  }

  @override
  String get tipApply => 'Usar esta sugestão';

  @override
  String tipWarmup(int percent) {
    return '$percent% do peso de trabalho';
  }

  @override
  String get tipWarmupHistory => 'seu aquecimento da última vez';

  @override
  String get tipWarmupHistoryScaled => 'seu aquecimento, ajustado para hoje';

  @override
  String get tipWarmupAdjusted => 'segue seu aquecimento';

  @override
  String get tipHistoryIncrease => 'topo de reps na última vez';

  @override
  String get tipHistoryDecrease => 'abaixo da faixa na última vez';

  @override
  String tipAimHigher(int reps) {
    String _temp0 = intl.Intl.pluralLogic(
      reps,
      locale: localeName,
      other: 'mais de $reps reps',
      one: 'mais de $reps rep',
    );
    return '$_temp0';
  }

  @override
  String get tipSynced => 'igual em todas as séries';

  @override
  String get tipSessionIncrease => 'última série foi leve';

  @override
  String get tipSessionTopHit => 'última série chegou ao topo';

  @override
  String get tipSessionCarry => 'igual à sua última série';

  @override
  String get tipSessionDecrease => 'última série ficou abaixo';

  @override
  String get tipWarmupIncrease => 'aquecimentos fortes hoje';

  @override
  String get tipWarmupDecrease => 'aquecimentos mais leves hoje';

  @override
  String get tipWarmupBased => 'com base no aquecimento de hoje';

  @override
  String tipDeload(int percent) {
    return 'deload, $percent% do habitual';
  }

  @override
  String get tipReadinessHold => 'mantido pela Prontidão';

  @override
  String get tipReadinessLighter => 'mais leve hoje';

  @override
  String tipPercent(String percent, String max) {
    return '$percent% do seu máximo de $max';
  }

  @override
  String percentShare(String percent) {
    return '$percent%';
  }

  @override
  String percentOfMax(String percent) {
    return '$percent% de 1RM';
  }

  @override
  String percentOfExercise(String percent, String exercise) {
    return '$percent% de $exercise';
  }

  @override
  String get tipAfterBreak => 'voltando de uma pausa';

  @override
  String tipDerived(int percent) {
    return '$percent% da série de trabalho';
  }

  @override
  String get tipDerivedSame => 'igual à série de trabalho';

  @override
  String tipDeloadBanner(String rir) {
    return 'Deload · RIR $rir ou mais. Pegue mais leve hoje.';
  }

  @override
  String tipBreakBanner(int days) {
    return '$days dias desde seu último treino. Não aumente o peso ainda.';
  }

  @override
  String get tipReferenceUse => 'Usar como nova referência';

  @override
  String get tipReferenceUndo => 'Nova referência · Desfazer';

  @override
  String get tipReferenceTitle => 'Usar hoje como nova referência?';

  @override
  String tipReferenceBody(String exercise) {
    return 'As dicas para $exercise vão contar a partir do treino de hoje. Seus resultados antigos ficam no histórico.';
  }

  @override
  String get tipReferenceConfirm => 'Usar';

  @override
  String get weeklyProgressTitle => 'Comparado à semana passada';

  @override
  String weeklyProgressBody(
    int previousWeek,
    String previousWeight,
    int week,
    String weight,
    String change,
  ) {
    return 'Última série de trabalho, mesmo dia:\nSemana $previousWeek: $previousWeight\nSemana $week: $weight\nMudança: $change';
  }

  @override
  String get refTitle => 'Referência de progresso';

  @override
  String get refAll =>
      'Todos os seus treinos contam para as dicas e para os valores mostrados nas séries vazias.';

  @override
  String refFrom(String date) {
    return 'Conta a partir do treino de $date. Treinos anteriores ficam fora das dicas e dos valores mostrados nas séries vazias; eles continuam no histórico.';
  }

  @override
  String get refClear => 'Contar todos';

  @override
  String get refMove => 'Mover';

  @override
  String get refChoose => 'Escolher treino';

  @override
  String get refPickTitle => 'Contar a partir de qual treino?';

  @override
  String get refPickHint =>
      'Este treino e os seguintes contam; os anteriores são ignorados.';

  @override
  String get plateButton => 'Anilhas';

  @override
  String get plateTitle => 'Anilhas';

  @override
  String get plateEzBar => 'Barra W';

  @override
  String get plateSmithBar => 'Barra do Smith';

  @override
  String get plateTrapBar => 'Barra hexagonal';

  @override
  String get plateNoBar => 'Sem barra';

  @override
  String plateSum(String bar, String side) {
    return '$bar + $side por lado';
  }

  @override
  String get platePerSide => 'Por lado';

  @override
  String get platePerSideDumbbell => 'Por lado do halter';

  @override
  String get plateNone => 'Sem anilhas, só a barra.';

  @override
  String plateCount(int count, String plate) {
    return '$count × $plate';
  }

  @override
  String plateNotExact(String weight) {
    return 'Não dá para montar $weight com suas anilhas.';
  }

  @override
  String plateUnderBar(String weight) {
    return '$weight é mais leve que a barra vazia.';
  }

  @override
  String plateUse(String weight) {
    return 'Usar $weight';
  }

  @override
  String workoutProgress(int done, int total) {
    return '$done de $total séries';
  }

  @override
  String get workoutMenu => 'Ações do treino';

  @override
  String get workoutEmpty => 'Nada planejado para este treino.';

  @override
  String get workoutGone => 'Este treino não existe mais.';

  @override
  String get resetWorkout => 'Zerar treino';

  @override
  String get resetWorkoutTitle => 'Começar este treino do zero?';

  @override
  String get resetWorkoutBody =>
      'Tudo o que foi registrado, pulado ou trocado nele será removido.';

  @override
  String get summaryTitle => 'Resumo';

  @override
  String get summaryDuration => 'Tempo';

  @override
  String get summaryVolume => 'Volume';

  @override
  String get summaryExercises => 'Exercícios';

  @override
  String get summarySets => 'Séries';

  @override
  String summaryRecords(String names) {
    return 'Novo recorde: $names';
  }

  @override
  String get sheetCancel => 'Cancelar';

  @override
  String get sheetSave => 'Salvar';

  @override
  String get sheetDone => 'Pronto';

  @override
  String setsDone(int done, int total) {
    return '$done/$total';
  }

  @override
  String get badgeAlternative => 'Alt';

  @override
  String badgeSuperset(int position, int total) {
    return 'SS $position/$total';
  }

  @override
  String get badgeSkipped => 'Pulado';

  @override
  String get badgeCompleted => 'Concluído';

  @override
  String get supersetGroupLabel => 'Superset';

  @override
  String supersetWithRest(String rest) {
    return 'Superset · descanso $rest após a rodada';
  }

  @override
  String get exerciseMenu => 'Ações do exercício';

  @override
  String get actionSwap => 'Trocar';

  @override
  String get actionEquipmentTaken => 'Equipamento ocupado';

  @override
  String takenTitle(String equipment) {
    return 'Ocupado: $equipment';
  }

  @override
  String takenSetsToDo(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$name · faltam $count séries',
      one: '$name · falta $count série',
    );
    return '$_temp0';
  }

  @override
  String get takenLater => 'Mais tarde neste treino';

  @override
  String takenDoFirst(String name) {
    return 'Fazer $name primeiro';
  }

  @override
  String takenThenBack(String name) {
    return 'Depois, voltar para $name';
  }

  @override
  String get takenInstead => 'Outra coisa agora';

  @override
  String takenLastTime(String set) {
    return 'última vez $set';
  }

  @override
  String get takenNotDone => 'nunca feito';

  @override
  String get takenSwapped => 'Trocado neste treino';

  @override
  String takenMoved(String name, String first) {
    return '$name vem depois de $first';
  }

  @override
  String get actionLogging => 'Como as séries são registradas';

  @override
  String get actionEditSets => 'Editar séries';

  @override
  String get editScopeTitle => 'Manter esta alteração para';

  @override
  String get editScopeToday => 'Só hoje';

  @override
  String get editScopeRoutine => 'Hoje e a rotina';

  @override
  String get editScopeProgram => 'Hoje e os próximos treinos do programa';

  @override
  String get editScopeProgramDetail =>
      'As semanas seguintes mantêm as próprias séries planejadas. Um alvo de RIR alterado muda no mesmo passo em cada semana; as outras alterações valem onde a semana tinha o mesmo plano de hoje.';

  @override
  String get actionAddNote => 'Adicionar nota';

  @override
  String get actionVideo => 'Vídeo';

  @override
  String get actionExerciseHistory => 'Histórico';

  @override
  String get actionSkip => 'Pular';

  @override
  String get skipExercise => 'Pular exercício';

  @override
  String get actionUnskip => 'Fazer mesmo assim';

  @override
  String get actionCompleteExercise => 'Concluir exercício';

  @override
  String get actionReopenExercise => 'Reabrir exercício';

  @override
  String get actionResetExercise => 'Zerar';

  @override
  String get resetExerciseTitle => 'Zerar este exercício?';

  @override
  String get resetExerciseBody =>
      'As séries registradas dele neste treino serão removidas.';

  @override
  String get actionRemoveFromWorkout => 'Remover do treino';

  @override
  String removeExerciseTitle(String name) {
    return 'Remover $name?';
  }

  @override
  String removeExerciseBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count séries registradas serão descartadas.',
      one: '$count série registrada será descartada.',
    );
    return '$_temp0 O programa mantém o exercício.';
  }

  @override
  String get sectionWarmup => 'Aquecimento';

  @override
  String get sectionWorking => 'Séries de trabalho';

  @override
  String get addSet => 'Adicionar série';

  @override
  String get removeSet => 'Remover série';

  @override
  String get removeSetSwipe => 'Remover';

  @override
  String get duplicateSetSwipe => 'Duplicar';

  @override
  String get setRemoved => 'Série removida';

  @override
  String get nextExercise => 'Próximo exercício';

  @override
  String startRest(String time) {
    return 'Descanso $time';
  }

  @override
  String restTaken(String time) {
    return 'descansou $time';
  }

  @override
  String secondsShort(int seconds) {
    return '$seconds s';
  }

  @override
  String minutesShort(int minutes) {
    return '$minutes min';
  }

  @override
  String minutesClock(String time) {
    return '$time min';
  }

  @override
  String hoursMinutesShort(int hours, String minutes) {
    return '$hours h $minutes min';
  }

  @override
  String weightChangeHint(String change) {
    return '$change de peso';
  }

  @override
  String holdSecondsIn(int seconds, String position) {
    return 'isometria de $seconds s, $position';
  }

  @override
  String tempoHint(String tempo) {
    return 'cadência $tempo';
  }

  @override
  String get effortLight => 'leve';

  @override
  String get effortModerate => 'moderado';

  @override
  String get effortHeavy => 'pesado';

  @override
  String get romPartialStretched => 'parciais no alongamento';

  @override
  String get romPartialShortened => 'parciais na contração';

  @override
  String get romFull => 'amplitude completa';

  @override
  String get positionStretched => 'alongado';

  @override
  String get positionContracted => 'contraído';

  @override
  String get notesPill => 'Notas';

  @override
  String notesCount(int count) {
    return 'Notas · $count';
  }

  @override
  String get notesTitle => 'Notas';

  @override
  String get notesEmpty => 'Nenhuma nota neste exercício ainda.';

  @override
  String notePosition(int cycle, int week) {
    return 'ciclo $cycle, semana $week';
  }

  @override
  String get noteEdited => 'editada';

  @override
  String get editNote => 'Editar nota';

  @override
  String get deleteNote => 'Excluir nota';

  @override
  String get deleteNoteTitle => 'Excluir esta nota?';

  @override
  String get deleteNoteBody => 'Não dá para recuperar depois.';

  @override
  String get noteHint => 'Como foi, um ajuste da máquina para lembrar…';

  @override
  String get alternativesPill => 'Alternativas';

  @override
  String get alternativesTitle => 'Trocar exercício';

  @override
  String alternativesFor(String name) {
    return 'No lugar de $name';
  }

  @override
  String get alternativeCurrent => 'Agora';

  @override
  String get alternativeOriginal => 'Programa';

  @override
  String get alternativesEmpty =>
      'O plano não tem alternativas para este exercício.';

  @override
  String get swapThisWorkout => 'Este treino';

  @override
  String get swapFromNowOn => 'De agora em diante';

  @override
  String get customExercise => 'Exercício personalizado';

  @override
  String get inputWeight => 'Peso';

  @override
  String get restKindSet => 'Descanso';

  @override
  String get restKindWarmup => 'Descanso do aquecimento';

  @override
  String get restAlertsTitle => 'Alertas do timer de descanso';

  @override
  String get restAlertsBody =>
      'Receba uma notificação quando o descanso acabar, mesmo com o app em segundo plano.';

  @override
  String get restAlertsLater => 'Agora não';

  @override
  String get restAlertsAllow => 'Ativar';

  @override
  String get restKindSuperset => 'Descanso do superset';

  @override
  String get restShorter => '−15 s';

  @override
  String get restLonger => '+15 s';

  @override
  String get restSkip => 'Pular';

  @override
  String get restMinimise => 'Minimizar timer';

  @override
  String get restExpand => 'Mostrar timer';

  @override
  String get restOverTitle => 'O descanso acabou';

  @override
  String get restRunningTitle => 'Descansando';

  @override
  String get restRunningBody => 'O timer apita quando o descanso acabar.';

  @override
  String get restOverBody => 'Hora da próxima série.';

  @override
  String restOverBodyFor(String name) {
    return 'Próxima série: $name';
  }

  @override
  String get finishWorkout => 'Finalizar treino';

  @override
  String get workoutFinished => 'Treino finalizado';

  @override
  String get reopenWorkout => 'Reabrir';

  @override
  String get workoutEdit => 'Editar';

  @override
  String get workoutEditing => 'Editando';

  @override
  String get workoutEditDone => 'Pronto';

  @override
  String get workoutTimesAction => 'Data e hora';

  @override
  String get workoutTimesTitle => 'Data e duração';

  @override
  String get workoutTimesHint =>
      'As séries acompanham o treino. Histórico, recordes e dicas contam o treino na nova data.';

  @override
  String get workoutTimesDay => 'Dia';

  @override
  String get workoutTimesStart => 'Início';

  @override
  String get workoutTimesDuration => 'Duração';

  @override
  String get workoutTimesShorter => '5 minutos a menos';

  @override
  String get workoutTimesLonger => '5 minutos a mais';

  @override
  String workoutTimesMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String get freeWorkout => 'Treino';

  @override
  String get columnSet => 'Série';

  @override
  String get columnTarget => 'Alvo';

  @override
  String get columnLastTime => 'Última vez';

  @override
  String get columnPlan => 'Alvo · última';

  @override
  String get columnWeight => 'kg';

  @override
  String get columnWeightText => 'Carga';

  @override
  String columnAddedWeight(String unit) {
    return '+$unit';
  }

  @override
  String get bodyweightLoad => 'PC';

  @override
  String bodyweightPlus(String load) {
    return 'PC +$load';
  }

  @override
  String get columnReps => 'Reps';

  @override
  String get columnSeconds => 'Seg';

  @override
  String get columnRir => 'RIR';

  @override
  String lastTime(String date) {
    return 'Última vez · $date';
  }

  @override
  String lastTimeAt(String date, int week) {
    return 'Última vez · $date · semana $week';
  }

  @override
  String get firstTime => 'Primeira vez neste exercício';

  @override
  String previousSet(String value) {
    return 'última $value';
  }

  @override
  String restLabel(String rest) {
    return 'Descanso $rest';
  }

  @override
  String yourNote(String date) {
    return 'Sua nota · $date';
  }

  @override
  String get outsidePlan => 'Fora do plano';

  @override
  String get logSet => 'Registrar série';

  @override
  String get unlogSet => 'Desfazer série';

  @override
  String holdSeconds(int seconds) {
    return 'isometria de $seconds s';
  }

  @override
  String get unknownExercise => 'Exercício desconhecido';

  @override
  String get extRowTitle => 'Importar de outro app';

  @override
  String get extRowHint =>
      'Hevy, Strong, FitNotes, Fitbod, um CSV do Sore Today ou o app SoreToday antigo';

  @override
  String extPreviewTitle(String app) {
    return 'Importar de $app';
  }

  @override
  String extPreviewIntro(String app) {
    return 'Nada foi salvo ainda. Confira o que vai entrar e depois importe. Os treinos entram fora de qualquer programa, com os nomes que têm em $app.';
  }

  @override
  String get extGroupContents => 'O que vai entrar';

  @override
  String get extWorkouts => 'Treinos';

  @override
  String get extSets => 'Séries';

  @override
  String get extDates => 'Datas';

  @override
  String extDateRange(String from, String to) {
    return '$from – $to';
  }

  @override
  String get extMatched => 'Exercícios encontrados';

  @override
  String get extCreated => 'Novos exercícios seus';

  @override
  String get extWalksGroup => 'Caminhadas';

  @override
  String get extWalks => 'Incluir caminhadas';

  @override
  String extWalksHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count treinos do arquivo são só uma caminhada.',
      one: '$count treino do arquivo é só uma caminhada.',
    );
    return '$_temp0';
  }

  @override
  String get extUnitGroup => 'Unidade de peso';

  @override
  String get extUnitHint =>
      'O arquivo não diz em que unidade estão os pesos. Escolha a unidade em que foram registrados.';

  @override
  String get extUnitKg => 'kg';

  @override
  String get extUnitLb => 'lb';

  @override
  String extDistanceNote(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count séries perdem a distância',
      one: '$count série perde a distância',
    );
    return 'Este app ainda não guarda distâncias: $_temp0. Peso, reps e tempo entram.';
  }

  @override
  String extSkippedNote(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count linhas não têm data, exercício ou nenhuma medida e ficam',
      one: '$count linha não tem data, exercício ou nenhuma medida e fica',
    );
    return '$_temp0 de fora.';
  }

  @override
  String extUnmatchedGroup(int count) {
    return 'Não encontrados na biblioteca ($count)';
  }

  @override
  String get extUnmatchedBody =>
      'Cada um vira um exercício seu. Se você souber qual exercício é, escolha-o.';

  @override
  String get extBecomesOwn => 'novo exercício seu';

  @override
  String extPickedAs(String name) {
    return 'como $name';
  }

  @override
  String get extPick => 'Escolher';

  @override
  String get extUnpick => 'Manter como exercício meu';

  @override
  String extImportButton(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Importar $count treinos',
      one: 'Importar $count treino',
    );
    return '$_temp0';
  }

  @override
  String extDoneBody(String app) {
    return 'Seu histórico de $app está no seu registro.';
  }

  @override
  String get extAdded => 'Treinos novos';

  @override
  String get extUpdated => 'Já estavam aqui, atualizados';

  @override
  String get extNewExercises => 'Exercícios novos';

  @override
  String get extErrorTitle => 'Não é possível importar este arquivo';

  @override
  String extErrorMissingColumn(String app, String column) {
    return 'Isto não é uma exportação de $app: falta a coluna “$column”.';
  }

  @override
  String extErrorLooksLike(String other) {
    return 'Parece uma exportação de $other. Escolha $other.';
  }

  @override
  String extErrorEmpty(String app) {
    return 'O arquivo está vazio. Exporte seu histórico de $app de novo.';
  }

  @override
  String extErrorNoSets(String app) {
    return 'Nenhuma linha desta exportação de $app é uma série com data, exercício e alguma medida.';
  }

  @override
  String extErrorUnreadable(String app) {
    return 'Não foi possível ler o arquivo. Escolha o arquivo CSV exportado de $app.';
  }

  @override
  String get extErrorAgain => 'Escolher outro arquivo';

  @override
  String get extErrorClose => 'Fechar';

  @override
  String get extSaveFailed =>
      'Não foi possível importar os treinos. Nada foi alterado.';

  @override
  String get shareMenu => 'Mais';

  @override
  String get shareAction => 'Compartilhar';

  @override
  String get shareRoutines => 'Compartilhar rotinas…';

  @override
  String get shareProgram => 'Compartilhar programa';

  @override
  String get shareImport => 'Importar um arquivo de plano';

  @override
  String get shareChooseRoutines => 'Quais rotinas?';

  @override
  String shareChooseButton(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Compartilhar $count rotinas',
      one: 'Compartilhar $count rotina',
      zero: 'Escolha rotinas',
    );
    return '$_temp0';
  }

  @override
  String get shareFailed => 'Não foi possível compartilhar o arquivo de plano';

  @override
  String shareImportTitle(String name) {
    return 'Importar “$name”';
  }

  @override
  String get shareImportTitlePlain => 'Importar este plano';

  @override
  String shareRoutineCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rotinas',
      one: '$count rotina',
    );
    return '$_temp0';
  }

  @override
  String shareProgramCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count programas',
      one: '$count programa',
    );
    return '$_temp0';
  }

  @override
  String get shareImportBody =>
      'Uma rotina ou programa que você já tem deste arquivo é atualizado; o resto é adicionado. Nada mais muda, e nenhum treino vem junto.';

  @override
  String get shareImportButton => 'Importar';

  @override
  String shareImported(int added, int updated) {
    return 'Plano importado: $added adicionados, $updated atualizados';
  }

  @override
  String get shareNotAPlan => 'Isto não é um arquivo de plano do Sore Today';

  @override
  String get shareIsBackup =>
      'Isto é um backup completo. Restaure em Ajustes → Dados.';

  @override
  String get shareNewer =>
      'Este plano vem de uma versão mais nova do app. Atualize o app primeiro.';

  @override
  String get shareDamaged =>
      'O arquivo de plano está danificado e não pode ser lido';

  @override
  String get shareReadFailed => 'Não foi possível ler o arquivo';

  @override
  String get shareCardTitle => 'Compartilhar treino';

  @override
  String get shareCardSquare => 'Quadrado';

  @override
  String get shareCardStory => 'Story';

  @override
  String get shareCardLight => 'Claro';

  @override
  String get shareCardDark => 'Escuro';

  @override
  String get shareCardHideWeights => 'Ocultar pesos';

  @override
  String get shareCardHideBodyWeight => 'Ocultar peso corporal';

  @override
  String get shareCardFailed => 'Não foi possível compartilhar a imagem';

  @override
  String shareCardBodyWeight(String weight) {
    return 'Peso corporal $weight';
  }

  @override
  String shareCardSets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count séries',
      one: '$count série',
    );
    return '$_temp0';
  }

  @override
  String shareCardMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '+$count exercícios',
      one: '+$count exercício',
    );
    return '$_temp0';
  }

  @override
  String get shareCardImageLabel => 'Imagem do treino';

  @override
  String get gymSettingsGroup => 'Academia';

  @override
  String get gymSettingsTitle => 'Academias e equipamento';

  @override
  String get gymSettingsNone =>
      'Nenhuma academia definida: todos os exercícios aparecem';

  @override
  String gymEquipmentCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count equipamentos',
      one: '$count equipamento',
      zero: 'Só peso corporal',
    );
    return '$_temp0';
  }

  @override
  String get gymListTitle => 'Academias';

  @override
  String get gymListIntro =>
      'Marque o que sua academia tem. Os exercícios sem equipamento lá ficam fora do caminho.';

  @override
  String get gymListEmptyTitle => 'Nenhuma academia ainda';

  @override
  String get gymListEmptyBody =>
      'Adicione o lugar onde você treina e marque o equipamento.';

  @override
  String get gymAdd => 'Adicionar academia';

  @override
  String get gymActive => 'Treinando aqui';

  @override
  String gymSetActive(String name) {
    return 'Treinar em $name';
  }

  @override
  String get gymNone => 'Sem academia';

  @override
  String get gymNoneHint => 'Todos os exercícios aparecem';

  @override
  String get gymNew => 'Nova academia';

  @override
  String get gymEdit => 'Editar academia';

  @override
  String get gymName => 'Nome';

  @override
  String get gymNameHint => 'Casa, Academia do bairro…';

  @override
  String get gymDefaultName => 'Minha academia';

  @override
  String get gymPresets => 'Começar de';

  @override
  String get gymPresetCommercial => 'Academia grande';

  @override
  String get gymPresetCommercialHint => 'Tudo';

  @override
  String get gymPresetHome => 'Academia em casa';

  @override
  String get gymPresetHomeHint => 'Halteres e um banco';

  @override
  String get gymPresetBodyweight => 'Peso corporal';

  @override
  String get gymPresetBodyweightHint => 'Sem equipamento';

  @override
  String get gymEquipment => 'Equipamento';

  @override
  String gymSelectedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count selecionados',
      one: '$count selecionado',
      zero: 'Nenhum selecionado',
    );
    return '$_temp0';
  }

  @override
  String get gymSummaryEmpty =>
      'Nada selecionado ainda, então só servem exercícios com peso corporal. Marque abaixo o que esta academia tem.';

  @override
  String gymSummaryShowAll(int count) {
    return 'Mostrar todos ($count)';
  }

  @override
  String get gymSummaryShowLess => 'Mostrar menos';

  @override
  String gymSummaryMore(int count) {
    return '+$count';
  }

  @override
  String get gymGroupFreeWeights => 'Pesos livres';

  @override
  String get gymGroupMachines => 'Máquinas e polias';

  @override
  String get gymGroupBodyweight => 'Peso corporal';

  @override
  String get gymGroupAccessories => 'Acessórios';

  @override
  String gymGroupCount(int selected, int total) {
    return '$selected de $total';
  }

  @override
  String get gymSelectAll => 'Selecionar tudo';

  @override
  String get gymSelectNone => 'Limpar';

  @override
  String get gymCategoryFreeWeights => 'Pesos livres';

  @override
  String get gymCategoryBenchesRacks => 'Bancos e racks';

  @override
  String get gymCategoryCable => 'Polias';

  @override
  String get gymCategoryMachines => 'Máquinas';

  @override
  String get gymCategoryBandsSuspension => 'Elásticos e suspensão';

  @override
  String get gymCategoryCardio => 'Cardio';

  @override
  String get gymCategoryAccessories => 'Acessórios';

  @override
  String get gymPresetHotel => 'Hotel';

  @override
  String get gymPresetHotelHint => 'Halteres leves e cardio';

  @override
  String get gymPresetOutdoors => 'Ao ar livre';

  @override
  String get gymPresetOutdoorsHint => 'Barras em um parque';

  @override
  String get gymSearchHint => 'Buscar equipamento';

  @override
  String gymSearchNone(String query) {
    return 'Nenhum equipamento corresponde a “$query”.';
  }

  @override
  String get gymWeights => 'Pesos';

  @override
  String get gymWeightsHint =>
      'Quais pesos esta academia tem, para as sugestões arredondarem para eles.';

  @override
  String get gymWeightDumbbells => 'Halteres';

  @override
  String get gymWeightKettlebells => 'Kettlebells';

  @override
  String get gymWeightPlates => 'Barra e anilhas';

  @override
  String get gymWeightStack => 'Pilhas de peso das máquinas';

  @override
  String get gymWeightsUsual => 'Conjunto comum';

  @override
  String gymWeightsSummary(int count, String from, String to) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pesos',
      one: '$count peso',
    );
    return '$_temp0 · $from–$to';
  }

  @override
  String get gymWeightsPick => 'Toque nos pesos que esta academia tem.';

  @override
  String get gymWeightsUseUsual => 'Usar o conjunto comum';

  @override
  String get gymWeightsDone => 'Pronto';

  @override
  String get gymPlatesFromSettings => 'Como nos Ajustes';

  @override
  String get gymPlatesOwn => 'Esta academia tem barra e anilhas próprias';

  @override
  String get gymPlatesOwnHint =>
      'Senão, valem as barras e anilhas dos Ajustes.';

  @override
  String get gymPlatesBar => 'Barra';

  @override
  String get gymPlatesSizes => 'Anilhas';

  @override
  String get gymStackFrom => 'Mais leve';

  @override
  String get gymStackTo => 'Mais pesado';

  @override
  String get gymStackStep => 'Passo';

  @override
  String gymStackSummary(String from, String to, String step) {
    return '$from–$to, de $step em $step';
  }

  @override
  String get gymChipNone => 'Sem academia';

  @override
  String gymChipLabel(String name) {
    return 'Treinando em $name. Mudar academia';
  }

  @override
  String get gymSwitchTitle => 'Onde você está treinando?';

  @override
  String get gymManage => 'Gerenciar academias';

  @override
  String get gymNote => 'Nota';

  @override
  String get gymNoteHint => 'Horário, o que falta…';

  @override
  String get gymMore => 'Mais';

  @override
  String get gymDuplicate => 'Duplicar';

  @override
  String gymCopyName(String name) {
    return '$name (cópia)';
  }

  @override
  String get gymDelete => 'Excluir academia';

  @override
  String gymDeleteTitle(String name) {
    return 'Excluir $name?';
  }

  @override
  String get gymDeleteBody =>
      'Seus treinos ficam. Só a academia e a lista de equipamentos dela somem.';

  @override
  String gymFilterOn(String name) {
    return 'Só o que $name permite';
  }

  @override
  String gymFilterHidden(int count, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Mais $count fora de $name',
      one: 'Mais $count fora de $name',
    );
    return '$_temp0';
  }

  @override
  String get gymFilterShowAll => 'Mostrar todos os exercícios';

  @override
  String gymMissing(String name, String equipment) {
    return '$name não tem: $equipment.';
  }

  @override
  String gymSuggested(String name) {
    return 'Possível em $name';
  }

  @override
  String get gymSuggestedAny => 'Mesmo músculo';

  @override
  String get gymSuggestedNone => 'Nada para este músculo é possível aqui.';

  @override
  String get gymChooseFromLibrary => 'Escolher da biblioteca';

  @override
  String get gymTrainedBefore => 'Já treinado';

  @override
  String get recTitle => 'Recuperação';

  @override
  String get recAllFresh => 'Tudo descansado';

  @override
  String get recAllFreshBody =>
      'Treine e o mapa mostra o que precisa de descanso.';

  @override
  String get recFront => 'Frente';

  @override
  String get recBack => 'Costas';

  @override
  String get recLegendTired => 'Cansado';

  @override
  String get recLegendFresh => 'Descansado';

  @override
  String get recFresh => 'Descansado';

  @override
  String recReadyIn(String time) {
    return 'descansado em $time';
  }

  @override
  String recDaysHours(int days, int hours) {
    return '$days d $hours h';
  }

  @override
  String recDays(int days) {
    return '$days d';
  }

  @override
  String recHours(int hours) {
    return '$hours h';
  }

  @override
  String get recUnderHour => 'menos de 1 h';

  @override
  String recPercent(int percent) {
    return '$percent%';
  }

  @override
  String get recReady => 'Pronto para treinar';

  @override
  String get recResting => 'Precisa de descanso';

  @override
  String recCardFresh(String muscles) {
    return 'Descansados: $muscles';
  }

  @override
  String recCardTired(String muscles) {
    return 'Recuperando: $muscles';
  }

  @override
  String get recOpenMap => 'Mapa de recuperação';

  @override
  String get recGenerate => 'Gerar treino';

  @override
  String get recGenerateHint =>
      'Com o que está descansado e o que sua academia tem';

  @override
  String get recHowTitle => 'Como isto é estimado';

  @override
  String get recHowBody =>
      'Séries pesadas cansam por completo o músculo-alvo do exercício e em parte os auxiliares. Músculos pequenos se recuperam em cerca de dois dias; os grandes, em até quatro.';

  @override
  String get genGym => 'Academia';

  @override
  String get genGymNone => 'Sem academia: todos os exercícios';

  @override
  String get genManageGyms => 'Gerenciar academias';

  @override
  String get genMinutes => 'Tempo';

  @override
  String get genFocusAuto => 'Auto';

  @override
  String get genFocusFullBody => 'Corpo inteiro';

  @override
  String get genFocusUpper => 'Superiores';

  @override
  String get genFocusLower => 'Inferiores';

  @override
  String get genFocusPush => 'Empurrar';

  @override
  String get genFocusPull => 'Puxar';

  @override
  String get genFocusLegs => 'Pernas';

  @override
  String get genRirHint =>
      'As séries de trabalho dizem quantas reps deixar em reserva';

  @override
  String genAutoPicked(String focus) {
    return 'Escolha automática: $focus, o mais descansado hoje';
  }

  @override
  String genSets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count séries',
      one: '$count série',
    );
    return '$_temp0';
  }

  @override
  String genAbout(int minutes) {
    return 'cerca de $minutes min';
  }

  @override
  String genSetsLine(int sets, String reps) {
    return '$sets × $reps';
  }

  @override
  String genWarmups(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count aquecimentos',
      one: '$count aquecimento',
    );
    return '$_temp0';
  }

  @override
  String get genReplace => 'Trocar';

  @override
  String get genRemove => 'Remover';

  @override
  String genReplaceTitle(String name) {
    return 'Trocar $name';
  }

  @override
  String get genShuffle => 'Embaralhar';

  @override
  String get genStart => 'Começar treino';

  @override
  String get genStartFailed => 'Não foi possível começar o treino';

  @override
  String get genEmptyTitle => 'Nada para escolher';

  @override
  String get genEmptyBody =>
      'Esta academia não tem equipamento para este foco. Tente outra academia ou outro foco.';

  @override
  String genWorkoutName(String focus) {
    return '$focus · gerado';
  }

  @override
  String get settingsGroupAppearance => 'Aparência';

  @override
  String get settingsGroupUnits => 'Unidades';

  @override
  String get settingsGroupTimer => 'Timer de descanso';

  @override
  String get settingsGroupWorkout => 'Treino';

  @override
  String get settingsGroupPlates => 'Calculadora de anilhas';

  @override
  String get settingsGroupProgram => 'Programa';

  @override
  String get settingsGroupData => 'Dados';

  @override
  String get settingsGroupAccount => 'Conta';

  @override
  String get settingsGroupAbout => 'Sobre';

  @override
  String get settingsTheme => 'Tema';

  @override
  String get settingsThemeSystem => 'Sistema';

  @override
  String get settingsThemeLight => 'Claro';

  @override
  String get settingsThemeDark => 'Escuro';

  @override
  String get settingsWeightUnit => 'Unidade de peso';

  @override
  String get settingsUnitKg => 'Quilos';

  @override
  String get settingsUnitLb => 'Libras';

  @override
  String get settingsUnitHint =>
      'Os pesos são sempre guardados em quilos e convertidos para exibição, então trocar a unidade nunca muda seu registro.';

  @override
  String get settingsTimerEnabled => 'Timer de descanso';

  @override
  String get settingsTimerEnabledOn =>
      'Começa sozinho quando você registra uma série.';

  @override
  String get settingsTimerEnabledOff => 'Desativado. Nunca começa sozinho.';

  @override
  String get settingsTimerStyle => 'Visual';

  @override
  String get settingsTimerStyleNormal => 'Cartão';

  @override
  String get settingsTimerStyleMini => 'Mini';

  @override
  String get settingsTimerStyleAutomatic => 'Auto';

  @override
  String get settingsTimerStyleNormalHint =>
      'Um cartão completo na parte de baixo da tela.';

  @override
  String get settingsTimerStyleMiniHint => 'Um pequeno círculo no canto.';

  @override
  String get settingsTimerStyleAutomaticHint =>
      'Um cartão que encolhe para um círculo após 15 segundos.';

  @override
  String get settingsTimerBeep => 'Som';

  @override
  String get settingsTimerBeepOff => 'Sem som';

  @override
  String get settingsTimerBeepEnd => 'Fim';

  @override
  String get settingsTimerBeepLast5 => '5 s';

  @override
  String get settingsTimerBeepLast10 => '10 s';

  @override
  String get settingsTimerBeepOffHint => 'Nenhum som.';

  @override
  String get settingsTimerBeepEndHint => 'Um bipe quando o descanso acaba.';

  @override
  String get settingsTimerBeepLast5Hint =>
      'Bipes nos últimos 5 segundos e no fim. Com o celular bloqueado, só o bipe final toca.';

  @override
  String get settingsTimerBeepLast10Hint =>
      'Bipes nos últimos 10 segundos e no fim. Com o celular bloqueado, só o bipe final toca.';

  @override
  String get settingsTimerLockedSilent => 'Permitir notificações';

  @override
  String get settingsTimerLockedSilentHint =>
      'As notificações estão desativadas, então um descanso que acaba com o celular bloqueado ou o app em segundo plano não faz som.';

  @override
  String get settingsTimerLowersAudio => 'Baixar outros áudios';

  @override
  String get settingsTimerLowersAudioHint =>
      'Abaixa a música ou o podcast enquanto o timer apita.';

  @override
  String get settingsTimerVibration => 'Vibração';

  @override
  String get settingsTimerVibrationHint => 'Vibra quando o descanso acaba.';

  @override
  String get settingsExtraSets => 'Séries extras';

  @override
  String get settingsExtraSetsHint =>
      'Adicione ou remova séries de trabalho durante o treino.';

  @override
  String get settingsProgressTips => 'Dicas de progresso';

  @override
  String get settingsProgressTipsHint =>
      'Sugestões de peso e reps para séries de aquecimento e de trabalho.';

  @override
  String get settingsPlatesCalculator => 'Calculadora de anilhas';

  @override
  String get settingsPlatesCalculatorHint =>
      'Mostra quais anilhas colocar em cada lado.';

  @override
  String get settingsPlatesConfig => 'Barras e anilhas';

  @override
  String settingsPlatesSummary(String bar, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count anilhas',
      one: '$count anilha',
    );
    return 'Barra de $bar · $_temp0';
  }

  @override
  String settingsPlatesUnitHint(String unit) {
    return 'Tudo aqui está em $unit. Você muda a unidade nos Ajustes.';
  }

  @override
  String get settingsPlatesGroupBars => 'Barras';

  @override
  String get settingsPlatesBarbell => 'Barra';

  @override
  String get settingsPlatesDumbbell => 'Haste de halter';

  @override
  String get settingsPlatesDumbbellHint =>
      'A haste vazia de um halter montável.';

  @override
  String get settingsPlatesOtherBar => 'Outra barra';

  @override
  String get settingsPlatesOtherBarHint => 'Uma barra W ou uma barra curta.';

  @override
  String get settingsPlatesGroupPlates => 'Anilhas';

  @override
  String get settingsPlatesListHint =>
      'Todos os tamanhos de anilha que você pode usar. Toque em um para remover.';

  @override
  String get settingsPlatesAdd => 'Adicionar';

  @override
  String get settingsPlatesAddHint => 'Nova anilha';

  @override
  String get settingsPlatesInvalid => 'Digite um peso acima de zero.';

  @override
  String get settingsPlatesDuplicate => 'Esta anilha já está na lista.';

  @override
  String settingsPlatesRemove(String plate) {
    return 'Remover $plate';
  }

  @override
  String get settingsPlatesRestore => 'Restaurar padrão';

  @override
  String get settingsShowSchedule => 'Agenda semanal';

  @override
  String get settingsShowScheduleHint =>
      'Mostra o calendário de dias de treino e descanso com os dias da semana do programa.';

  @override
  String get settingsDataExport => 'Exportar um backup';

  @override
  String get settingsDataExportHint =>
      'Programas, exercícios, treinos, notas, ajustes e dados de saúde em um só arquivo.';

  @override
  String get settingsAutoBackup => 'Backup automático';

  @override
  String settingsAutoBackupOffHint(String store) {
    return 'Desativado. Após cada exercício e cada treino que você termina, atualiza um arquivo de backup em uma pasta que você escolhe. Ele deixa de fora dados de saúde, frequência cardíaca e treinos de $store; Exportar um backup inclui tudo isso.';
  }

  @override
  String settingsAutoBackupOnHint(String folder, String store) {
    return 'Ativado. Após cada exercício e cada treino que você termina, o arquivo de backup em $folder é atualizado. Ele deixa de fora dados de saúde, frequência cardíaca e treinos de $store.';
  }

  @override
  String settingsAutoBackupLastSaved(String folder, String store, String when) {
    return 'Ativado. Após cada exercício e cada treino que você termina, o arquivo de backup em $folder é atualizado. Ele deixa de fora dados de saúde, frequência cardíaca e treinos de $store. Último: $when.';
  }

  @override
  String settingsAutoBackupFolderLost(String folder) {
    return 'Não dá mais para acessar $folder. Toque para escolher a pasta de novo.';
  }

  @override
  String settingsAutoBackupFailed(String folder) {
    return 'O último backup em $folder não foi salvo. Toque para tentar de novo.';
  }

  @override
  String get settingsAutoBackupSomeFolder => 'sua pasta';

  @override
  String get settingsAutoBackupNow => 'Fazer backup agora';

  @override
  String get settingsAutoBackupChangeFolder => 'Escolher outra pasta';

  @override
  String get settingsAutoBackupTurnOff => 'Desativar';

  @override
  String settingsAutoBackupTurnedOn(String folder) {
    return 'Os backups serão salvos em $folder';
  }

  @override
  String settingsAutoBackupSaved(String folder) {
    return 'Backup salvo em $folder';
  }

  @override
  String settingsAutoBackupNotSaved(String folder) {
    return 'Não foi possível salvar o backup em $folder';
  }

  @override
  String get settingsAutoBackupNoFolder => 'Não foi possível abrir essa pasta';

  @override
  String get settingsAutoBackupTurnedOff => 'Backup automático desativado';

  @override
  String get settingsDataExportCsv => 'Exportar CSV';

  @override
  String get settingsDataExportCsvHint =>
      'Treinos, peso corporal, medidas e dias de bem-estar como arquivos de planilha.';

  @override
  String get settingsDataExportCsvEmpty => 'Nada para exportar ainda';

  @override
  String get settingsDataImport => 'Importar de um arquivo';

  @override
  String get settingsDataImportHint =>
      'Um backup do Sore Today ou uma exportação do app SoreToday antigo.';

  @override
  String get settingsDataDeleteHistory => 'Excluir histórico de treinos';

  @override
  String get settingsDataDeleteHistoryHint =>
      'Remove todos os treinos e séries registradas.';

  @override
  String get settingsDataDeleteEverything => 'Excluir tudo';

  @override
  String get settingsDataDeleteEverythingHint =>
      'Remove seus planos, treinos, peso corporal, medidas e dados de Bem-estar. Os ajustes ficam.';

  @override
  String get settingsDataExportFailed => 'Não foi possível exportar seus dados';

  @override
  String get settingsDataImportNotRecognised =>
      'Este arquivo não é um backup do Sore Today nem uma exportação do SoreToday';

  @override
  String get settingsDataImportNewer =>
      'Este backup vem de uma versão mais nova do app. Atualize o app e tente de novo.';

  @override
  String get settingsDataImportDamaged =>
      'Este backup está danificado e não pode ser lido. Nada foi alterado.';

  @override
  String get settingsDataImportFailed =>
      'Não foi possível importar o arquivo. Nada foi alterado.';

  @override
  String get settingsDataImportDoneTitle => 'Importação concluída';

  @override
  String get settingsDataImportBackupBody =>
      'O backup foi somado ao que já estava aqui; o que existia nos dois agora está como no backup.';

  @override
  String settingsDataImportLegacyBody(String program) {
    return 'O programa que você segue agora é $program.';
  }

  @override
  String get settingsDataResultPrograms => 'Programas';

  @override
  String get settingsDataResultExercises => 'Exercícios';

  @override
  String get settingsDataResultWorkouts => 'Treinos';

  @override
  String get settingsDataResultSets => 'Séries';

  @override
  String get settingsDataResultNotes => 'Notas';

  @override
  String get settingsDataResultSettings => 'Ajustes trazidos';

  @override
  String settingsDataWarnings(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count itens para conferir',
      one: '$count item para conferir',
    );
    return '$_temp0';
  }

  @override
  String get settingsDataDone => 'Pronto';

  @override
  String get settingsDataHistoryDeleted => 'Histórico de treinos excluído';

  @override
  String get settingsDataEverythingDeleted => 'Todos os dados excluídos';

  @override
  String get settingsDataDeleteFailed =>
      'Não foi possível excluir. Nada foi alterado.';

  @override
  String get settingsDataDeleteHistoryTitle => 'Excluir histórico de treinos?';

  @override
  String get settingsDataDeleteHistoryBody =>
      'Todos os treinos e séries registradas serão apagados para sempre. Seus programas, exercícios, notas e ajustes ficam.';

  @override
  String get settingsDataDeleteEverythingTitle => 'Excluir tudo?';

  @override
  String get settingsDataDeleteEverythingBody =>
      'Programas, rotinas, exercícios, treinos, notas, academias, peso corporal, medidas, fotos de progresso e dados de Bem-estar serão apagados para sempre. Só os seus ajustes ficam. Exporte um backup antes se quiser ter os dados de volta um dia; as fotos não vão nele.';

  @override
  String get settingsDataConfirmWord => 'EXCLUIR';

  @override
  String settingsDataConfirmPrompt(String word) {
    return 'Digite $word para confirmar';
  }

  @override
  String get settingsDataConfirmCancel => 'Cancelar';

  @override
  String get settingsDataConfirmDelete => 'Excluir para sempre';

  @override
  String get settingsAccountTitle => 'Login e sincronização';

  @override
  String get settingsAccountBody =>
      'Entre para manter seus treinos seguros e iguais em todos os aparelhos. Sem uma conta, tudo fica neste celular.';

  @override
  String get settingsAccountApple => 'Entrar com a Apple';

  @override
  String get settingsAccountGoogle => 'Entrar com o Google';

  @override
  String get settingsAccountEmail => 'Entrar com e-mail';

  @override
  String get accountTermsNote =>
      'Ao entrar, você aceita os Termos de uso. A Política de privacidade diz o que é guardado e como excluir.';

  @override
  String accountTermsNoteOther(String name) {
    return 'Ao entrar, você aceita os Termos de uso. $name é mantido por outra pessoa, então pergunte a ela como trata seus dados.';
  }

  @override
  String get accountSignedIn => 'Conta conectada';

  @override
  String get accountSyncNow => 'Sincronizar agora';

  @override
  String get accountSyncing => 'Sincronizando…';

  @override
  String accountLastSynced(String time) {
    return 'Última sincronização: $time';
  }

  @override
  String get accountNeverSynced => 'Ainda não sincronizado';

  @override
  String get accountSyncOffline =>
      'Sem conexão. As alterações esperam neste celular e sobem depois.';

  @override
  String get accountSyncSignedOut =>
      'A sessão expirou. Entre de novo para continuar sincronizando.';

  @override
  String get accountSyncServer =>
      'O servidor não aceitou as alterações. Elas ficam neste celular; tente de novo mais tarde.';

  @override
  String get accountSignOut => 'Sair';

  @override
  String get accountSignOutTitle => 'Sair da conta?';

  @override
  String get accountSignOutBody =>
      'Seus dados ficam neste celular. O que você alterar fora da conta sobe quando você entrar de novo.';

  @override
  String get accountDelete => 'Excluir conta';

  @override
  String get accountDeleteTitle => 'Excluir sua conta?';

  @override
  String get accountDeleteBody =>
      'Sua conta e tudo o que foi sincronizado com ela são excluídos do servidor para sempre. O que está neste celular fica aqui.';

  @override
  String get accountDeleteDone => 'Conta excluída';

  @override
  String get accountSignInStaysTitle =>
      'Seus dados foram excluídos; seu login, não';

  @override
  String accountSignInStaysOurs(String email) {
    return 'Tudo o que estava na sua conta foi apagado. Não foi possível excluir o login com o seu e-mail. Escreva para $email e nós o excluímos.';
  }

  @override
  String get accountSignInStaysOther =>
      'Tudo o que estava na sua conta foi apagado. Não foi possível excluir o login com o seu e-mail. Peça a quem mantém este servidor para excluí-lo.';

  @override
  String get accountDeleteFailed =>
      'Não foi possível excluir a conta. Tente de novo quando estiver on-line.';

  @override
  String get accountEmailHint => 'E-mail';

  @override
  String get accountEmailSend => 'Enviar código';

  @override
  String accountEmailSent(String email) {
    return 'Enviamos um código para $email. Digite-o aqui ou abra o link do e-mail neste celular.';
  }

  @override
  String get accountCodeHint => 'Código do e-mail';

  @override
  String get accountCodeVerify => 'Entrar';

  @override
  String get accountSignInWrongCode =>
      'Esse código não funcionou. Confira ou peça um novo.';

  @override
  String get accountSignInOffline =>
      'Sem conexão. Tente de novo quando estiver on-line.';

  @override
  String get accountSignInFailed => 'Não foi possível entrar. Tente de novo.';

  @override
  String get accountSwitchTitle => 'Este celular tem os dados de outra conta';

  @override
  String get accountSwitchBody =>
      'Os treinos neste celular são da conta que estava conectada antes e não se misturam com esta. Faça um backup antes se quiser guardá-los e depois substitua pelos dados desta conta.';

  @override
  String get accountSwitchBackup => 'Fazer backup antes';

  @override
  String get accountSwitchReplace => 'Substituir por esta conta';

  @override
  String get accountSwitchCancel => 'Sair de novo';

  @override
  String get settingsAboutVersion => 'Versão';

  @override
  String settingsAboutVersionValue(String version, String build) {
    return '$version ($build)';
  }

  @override
  String get settingsAboutPrivacy => 'Política de privacidade';

  @override
  String get settingsAboutTerms => 'Termos de uso';

  @override
  String get settingsAboutSupport => 'Suporte';

  @override
  String get settingsAboutHealth => 'Não é um dispositivo médico';

  @override
  String get settingsAboutHealthHint =>
      'Prontidão, recuperação e idade biológica são estimativas. Fale com um médico antes de começar a treinar ou quando algo doer.';

  @override
  String get settingsAboutLicences => 'Licenças';

  @override
  String get settingsAboutLicencesHint =>
      'Software de código aberto neste app.';

  @override
  String get mediaPlay => 'Reproduzir animação';

  @override
  String get mediaPause => 'Pausar animação';

  @override
  String get mediaShow => 'Mostrar o movimento';

  @override
  String get mediaWrongPicture => 'Imagem errada?';

  @override
  String get mediaPictureChoose => 'Escolher o exercício certo';

  @override
  String get mediaPictureNone => 'Não mostrar imagem';

  @override
  String get tabToday => 'Hoje';

  @override
  String get tabWorkouts => 'Treinos';

  @override
  String get quickEmpty => 'Vazio';

  @override
  String get quickSmart => 'Inteligente';

  @override
  String get quickCardio => 'Cardio';

  @override
  String get quickEmptyCaption => 'Adicione no caminho';

  @override
  String quickSmartCaption(String what, int minutes) {
    return '$what · $minutes min';
  }

  @override
  String get wkProgramTitle => 'Programa';

  @override
  String get wkAllPrograms => 'Todos os programas';

  @override
  String planWeek(String unit, int week) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Ciclo',
      'other': 'Semana',
    });
    return '$_temp0 $week';
  }

  @override
  String wkWeekOf(String unit, int week, int weeks) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Ciclo',
      'other': 'Semana',
    });
    return '$_temp0 $week de $weeks';
  }

  @override
  String wkDaysAWeek(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dias por semana',
      one: '$count dia por semana',
    );
    return '$_temp0';
  }

  @override
  String wkCycleDone(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Execução terminada',
      'other': 'Ciclo terminado',
    });
    return '$_temp0';
  }

  @override
  String get wkDayToday => 'Hoje';

  @override
  String get wkDayUpNext => 'A seguir';

  @override
  String get wkOpenProgram => 'Abrir programa';

  @override
  String get wkNoProgramTitle => 'Treine com um programa';

  @override
  String get wkNoProgramBody =>
      'Um programa planeja suas semanas: quais dias, quais exercícios e com que esforço. A tela Hoje passa a mostrar cada dia para você.';

  @override
  String get wkRoutinesTitle => 'Minhas rotinas';

  @override
  String wkSeeAll(int count) {
    return 'Ver todas ($count)';
  }

  @override
  String wkFolderLine(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Pasta · $count rotinas',
      one: 'Pasta · $count rotina',
    );
    return '$_temp0';
  }

  @override
  String get wkNoRoutinesLine =>
      'Seus próprios treinos, para começar em qualquer dia.';

  @override
  String get wkPlansTitle => 'Comece por um plano';

  @override
  String get wkReadyMade => 'Planos prontos';

  @override
  String get wkReadyMadeSub =>
      'Programas e rotinas para adicionar e deixar do seu jeito';

  @override
  String get wkImport => 'Importar';

  @override
  String get wkImportSub => 'Um arquivo de plano, um programa ou seu histórico';

  @override
  String get wkNewProgramSub =>
      'Suas próprias semanas e dias, montados do zero';

  @override
  String get wkImportPlanFile => 'Um arquivo de plano';

  @override
  String get wkImportPlanFileSub =>
      'Rotinas ou um programa que alguém compartilhou';

  @override
  String get wkImportProgram => 'Um programa ou uma exportação do SoreToday';

  @override
  String get wkImportProgramSub =>
      'Um arquivo de programa, ou tudo do app antigo';

  @override
  String get wkImportHistory => 'Histórico de outro app';

  @override
  String get wkImportHistorySub => 'Hevy, Strong, FitNotes ou Fitbod';

  @override
  String get wkSearch => 'Buscar';

  @override
  String get wkSearchHint => 'Rotinas e programas';

  @override
  String wkSearchNothing(String query) {
    return 'Nada corresponde a “$query”';
  }

  @override
  String get wkActiveProgram => 'Seguindo agora';

  @override
  String get progressEmptyTitle => 'Seu progresso aparece aqui';

  @override
  String get progressEmptyBody =>
      'Gráficos, recordes, volume muscular e recuperação se preenchem conforme você treina. Registre seu peso e suas medidas acima quando quiser.';

  @override
  String get progressEmptyAction => 'Começar seu primeiro treino';

  @override
  String gymChipToday(String name) {
    return '$name · hoje';
  }

  @override
  String get gymTodayTitle => 'Onde você treina hoje?';

  @override
  String get gymTodayYours => 'Suas academias';

  @override
  String get gymTodayTravelling => 'Viajando hoje';

  @override
  String gymUsualName(String name) {
    return '$name (habitual)';
  }

  @override
  String gymMakeUsual(String name) {
    return 'Tornar $name sua academia habitual';
  }

  @override
  String get gymTravelHotel => 'Academia do hotel';

  @override
  String get gymTravelOutdoors => 'Parque ou ao ar livre';

  @override
  String get gymTravelBodyweight => 'Sem equipamento';

  @override
  String smartTodayMinutes(int minutes) {
    return '~$minutes min';
  }

  @override
  String get smartTodaySetProfile =>
      'Defina seu objetivo para um treino mais certeiro';

  @override
  String get smartTodayAdjust => 'Ajustar';

  @override
  String get todayPickDay => 'Escolher outro dia';

  @override
  String todayPickDayTitle(String unit, int week) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Ciclo',
      'other': 'Semana',
    });
    return '$_temp0 $week: escolha um dia';
  }

  @override
  String todayPickDayOption(String day, String status) {
    return '$day · $status';
  }

  @override
  String get todayModeProgram => 'Programa';

  @override
  String get todayModeRoutine => 'Rotina';

  @override
  String get todayModeSmart => 'Inteligente';

  @override
  String get todayNoProgramBody =>
      'Um programa planeja as semanas para você: quais dias, quais exercícios e com que esforço. Escolha um pronto, ou treine com suas rotinas ou com um treino Inteligente.';

  @override
  String get todayEmptyWorkoutHint =>
      'Um treino vazio começa sem exercícios: adicione no caminho.';

  @override
  String get glanceStrength => 'Força';

  @override
  String glanceOf(int done, int total) {
    return '$done de $total';
  }

  @override
  String glanceDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'dias',
      one: 'dia',
    );
    return '$_temp0';
  }

  @override
  String get glanceMinutes => 'minutos';

  @override
  String get glanceRecovery => 'Recuperação';

  @override
  String get glanceFresh => 'Descansado';

  @override
  String get glanceAllReady => 'todos os músculos prontos';

  @override
  String get glanceResting => 'ainda recuperando';

  @override
  String get tabProgress => 'Progresso';

  @override
  String get tabProfile => 'Perfil';

  @override
  String get workoutsHistory => 'Histórico';

  @override
  String get exLinkLibrary => 'Vincular a exercício da biblioteca';

  @override
  String get exLinkedLibrary => 'Exercício da biblioteca';

  @override
  String get exUnlinkLibrary => 'Desvincular';

  @override
  String get exLinkPickLibrary => 'Escolha um exercício da biblioteca';

  @override
  String get exHistoryAllWorkouts => 'Todos os treinos';

  @override
  String get exHistoryOutsidePrograms => 'Fora de programas';

  @override
  String get exHistoryAllWeeks => 'Todas as semanas';

  @override
  String get exHistoryFilterTitle => 'Mostrar treinos';

  @override
  String get exHistoryWeekTitle => 'Semana';

  @override
  String exHistoryWeek(int week) {
    return 'Semana $week';
  }

  @override
  String get libMuscleNeck => 'Pescoço';

  @override
  String get libMuscleFrontDelts => 'Deltoide anterior';

  @override
  String get libMuscleObliques => 'Oblíquos';

  @override
  String get libMuscleSerratus => 'Serrátil';

  @override
  String get libMuscleAbductors => 'Abdutores';

  @override
  String get libMuscleHipFlexors => 'Flexores do quadril';

  @override
  String get libRegionChest => 'Peito';

  @override
  String get libRegionBack => 'Costas';

  @override
  String get libRegionShoulders => 'Ombros';

  @override
  String get libRegionArms => 'Braços';

  @override
  String get libRegionCore => 'Core';

  @override
  String get libRegionLegs => 'Pernas';

  @override
  String get libRegionCardio => 'Cardio';

  @override
  String get libRegionOther => 'Outros';

  @override
  String get libEqBodyweight => 'Peso corporal';

  @override
  String get libEqBarbell => 'Barra';

  @override
  String get libEqDumbbell => 'Halteres';

  @override
  String get libEqKettlebell => 'Kettlebell';

  @override
  String get libEqEzBar => 'Barra W';

  @override
  String get libEqTrapBar => 'Barra hexagonal';

  @override
  String get libEqCable => 'Polia';

  @override
  String get libEqMachine => 'Máquina';

  @override
  String get libEqSmithMachine => 'Smith';

  @override
  String get libEqSledMachine => 'Leg press / hack';

  @override
  String get libEqBand => 'Elástico';

  @override
  String get libEqPullUpBar => 'Barra fixa';

  @override
  String get libEqDipStation => 'Barras paralelas';

  @override
  String get libEqBench => 'Banco';

  @override
  String get libEqAddedWeight => 'Peso adicional';

  @override
  String get libEqStabilityBall => 'Bola suíça';

  @override
  String get libEqMedicineBall => 'Medicine ball';

  @override
  String get libEqBosu => 'Bosu';

  @override
  String get libEqFoamRoller => 'Rolo de liberação';

  @override
  String get libEqAbWheel => 'Roda abdominal';

  @override
  String get libEqRope => 'Corda';

  @override
  String get libEqCardioMachine => 'Aparelho de cardio';

  @override
  String get libEqOther => 'Outros';

  @override
  String get libSourceAll => 'Todos';

  @override
  String get libSourceUsed => 'Usados';

  @override
  String get libSourceMine => 'Meus';

  @override
  String get libSourceLibrary => 'Biblioteca';

  @override
  String get libFilterMuscle => 'Músculo';

  @override
  String get libFilterEquipment => 'Equipamento';

  @override
  String get libFilterAllMuscles => 'Todos os músculos';

  @override
  String get libFilterAnyEquipment => 'Todo o equipamento';

  @override
  String get libFilterClear => 'Limpar';

  @override
  String get libNoMuscle => 'Nenhum';

  @override
  String get libFieldSecondary => 'Também trabalha';

  @override
  String get libChoose => 'Escolher';

  @override
  String get libDone => 'Pronto';

  @override
  String get libSteps => 'Como fazer';

  @override
  String get libNoVideo => 'Nenhum vídeo ainda';

  @override
  String get libAddVideo => 'Adicionar link de vídeo';

  @override
  String get libVideoLink => 'Link do vídeo';

  @override
  String get libVideoSheetBody =>
      'Cole um link do YouTube e o exercício ganha a prévia dele.';

  @override
  String get libVideoHint => 'https://youtu.be/…';

  @override
  String get libVideoRemove => 'Remover link';

  @override
  String get libPickerTitle => 'Escolher exercício';

  @override
  String get libPickerRecent => 'Recentes';

  @override
  String get libPickerOther => 'Outros exercícios';

  @override
  String get libPickerDetails => 'Detalhes do exercício';

  @override
  String libShowResults(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Mostrar $count exercícios',
      one: 'Mostrar $count exercício',
      zero: 'Nenhum exercício',
    );
    return '$_temp0';
  }

  @override
  String libFilterMuscleCount(int count) {
    return '$count músculos';
  }

  @override
  String libFilterEquipmentCount(int count) {
    return 'Equipamento · $count';
  }

  @override
  String libStepCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count passos',
      one: '$count passo',
    );
    return '$_temp0';
  }

  @override
  String libPickerCreate(String name) {
    return 'Criar “$name”';
  }

  @override
  String get actionSave => 'Salvar';

  @override
  String get actionDelete => 'Excluir';

  @override
  String get statRecord => 'Recorde pessoal';

  @override
  String statMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String statHoursMinutes(int hours, String minutes) {
    return '$hours h $minutes min';
  }

  @override
  String statReps(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count reps',
      one: '$count rep',
    );
    return '$_temp0';
  }

  @override
  String statWorkouts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count treinos',
      one: '$count treino',
    );
    return '$_temp0';
  }

  @override
  String get statToday => 'Hoje';

  @override
  String get statYesterday => 'Ontem';

  @override
  String statDaysAgo(int days) {
    return 'Há $days dias';
  }

  @override
  String statCycleWeek(int cycle, int week) {
    return 'Ciclo $cycle · Semana $week';
  }

  @override
  String get muscleChest => 'Peito';

  @override
  String get muscleBack => 'Costas';

  @override
  String get muscleLats => 'Dorsais';

  @override
  String get muscleMidBack => 'Meio das costas';

  @override
  String get muscleLowerBack => 'Lombar';

  @override
  String get muscleTraps => 'Trapézio';

  @override
  String get muscleShoulders => 'Ombros';

  @override
  String get muscleSideDelts => 'Deltoide lateral';

  @override
  String get muscleRearDelts => 'Deltoide posterior';

  @override
  String get muscleBiceps => 'Bíceps';

  @override
  String get muscleTriceps => 'Tríceps';

  @override
  String get muscleForearms => 'Antebraços';

  @override
  String get muscleAbs => 'Abdômen';

  @override
  String get muscleGlutes => 'Glúteos';

  @override
  String get muscleQuads => 'Quadríceps';

  @override
  String get muscleHamstrings => 'Posterior de coxa';

  @override
  String get muscleAdductors => 'Adutores';

  @override
  String get muscleCalves => 'Panturrilhas';

  @override
  String get muscleLegs => 'Pernas';

  @override
  String get muscleFullBody => 'Corpo inteiro';

  @override
  String get muscleCardio => 'Cardio';

  @override
  String get muscleWeakPoint => 'Ponto fraco';

  @override
  String get muscleOther => 'Outros';

  @override
  String get exSearchHint => 'Buscar exercícios';

  @override
  String get exFilterUsed => 'Usados por mim';

  @override
  String get exGroupAlphabet => 'A–Z';

  @override
  String get exGroupMuscle => 'Músculo';

  @override
  String exCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count exercícios',
      one: '$count exercício',
    );
    return '$_temp0';
  }

  @override
  String get exNeverDone => 'Nunca feito';

  @override
  String get exOwn => 'Próprio';

  @override
  String get exArchived => 'Excluído';

  @override
  String get exAdd => 'Novo exercício';

  @override
  String get exEdit => 'Editar exercício';

  @override
  String get exDelete => 'Excluir exercício';

  @override
  String get exFieldName => 'Nome';

  @override
  String get exFieldNameHint => 'ex.: Elevação em Y na polia';

  @override
  String get exFieldMuscle => 'Grupo muscular';

  @override
  String get exFieldPhoto => 'Foto';

  @override
  String get exPhotoChange => 'Alterar';

  @override
  String get exPhotoRemove => 'Remover';

  @override
  String get exPhotoNotSaved =>
      'O exercício foi salvo, mas a foto não. Tente adicionar a foto de novo.';

  @override
  String get exPhotoShow => 'Mostrar a foto';

  @override
  String get exPhotoPrivacy =>
      'Fica neste celular. Não é sincronizada nem incluída nos backups e exportações deste app.';

  @override
  String get exFieldVideo => 'Link do vídeo';

  @override
  String get exFieldVideoHint => 'Link do YouTube (opcional)';

  @override
  String get exFieldMeasure => 'Medido por';

  @override
  String get exMeasureWeight => 'Peso × reps';

  @override
  String get exMeasureTime => 'Tempo';

  @override
  String get exMeasureText => 'Texto';

  @override
  String get exMeasureWeightHelp => 'Peso e repetições.';

  @override
  String get exMeasureTimeHelp =>
      'Segundos em vez de repetições, ex.: prancha.';

  @override
  String get exMeasureTextHelp =>
      'Uma palavra em vez de um peso, ex.: a cor de um elástico.';

  @override
  String get exMeasureChoice => 'Lista';

  @override
  String get exMeasureChoiceHelp =>
      'Escolha a carga de cada série na sua própria lista, ex.: cores de elástico. As reps continuam sendo números.';

  @override
  String get choiceValues => 'Valores, em ordem';

  @override
  String get choiceLaterIs => 'Mais abaixo na lista é';

  @override
  String get choiceHarder => 'Mais difícil';

  @override
  String get choiceEasier => 'Mais fácil';

  @override
  String get choiceAdd => 'Adicionar valor';

  @override
  String get choiceNewHint => 'Novo valor, ex.: Verde';

  @override
  String get choiceLabelHint => 'Nome';

  @override
  String choiceRemove(String label) {
    return 'Remover $label';
  }

  @override
  String choiceColour(String label) {
    return 'Cor de $label';
  }

  @override
  String get choiceNoColour => 'Sem cor';

  @override
  String get choiceEmpty => 'Adicione os valores para escolher, em ordem.';

  @override
  String get choiceUseSaved => 'Usar uma lista';

  @override
  String get choiceSave => 'Salvar lista';

  @override
  String get choiceSaveTitle => 'Salvar esta lista';

  @override
  String get choiceSaveBody =>
      'Listas salvas podem ser usadas em qualquer plano. Cada plano mantém a própria cópia.';

  @override
  String get choiceSaveName => 'Nome da lista';

  @override
  String choiceSaved(String name) {
    return 'Salva como $name';
  }

  @override
  String get choiceBuiltIn => 'Do app';

  @override
  String get choiceYourLists => 'Suas listas';

  @override
  String get choiceResistanceBands => 'Elásticos de resistência (cores)';

  @override
  String get choiceAssistanceBands => 'Elásticos de assistência (cores)';

  @override
  String choiceListSummary(int count, String direction) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count valores',
      one: '$count valor',
    );
    return '$_temp0 · $direction';
  }

  @override
  String get choiceHarderDown => 'mais difícil para baixo na lista';

  @override
  String get choiceEasierDown => 'mais fácil para baixo na lista';

  @override
  String choiceDeleteSaved(String name) {
    return 'Excluir $name';
  }

  @override
  String get choicePick => 'Escolha um valor';

  @override
  String get choiceNoList =>
      'Este exercício ainda não tem lista. Adicione valores no plano.';

  @override
  String get choiceClear => 'Limpar';

  @override
  String choiceTip(int reps, String from, String value) {
    return '$reps reps com $from na última vez: tente $value';
  }

  @override
  String get choiceRecordHardest => 'Valor mais difícil';

  @override
  String get choiceRecordMostReps => 'Mais reps por valor';

  @override
  String get choiceProgressHint =>
      'Valor mais difícil de cada treino; mais alto é mais difícil.';

  @override
  String choiceRepsAt(int reps) {
    return '$reps reps';
  }

  @override
  String get exNameRequired => 'Dê um nome ao exercício';

  @override
  String get exVideoInvalid => 'Isto não parece um link';

  @override
  String exDeleteTitle(String name) {
    return 'Excluir $name?';
  }

  @override
  String get exDeleteBody =>
      'Ele sai da lista de exercícios. Os treinos em que você o fez ficam como estão.';

  @override
  String get exEmptyTitle => 'Nenhum exercício ainda';

  @override
  String get exEmptyBody => 'Importe um programa ou adicione um exercício seu.';

  @override
  String get exNoMatchTitle => 'Nada encontrado';

  @override
  String get exNoMatchBody => 'Tente outro nome ou limpe os filtros.';

  @override
  String get exClearFilters => 'Limpar filtros';

  @override
  String get exWatchVideo => 'Ver vídeo';

  @override
  String get exOpenVideo => 'Abrir vídeo';

  @override
  String get exCoachNote => 'Do programa';

  @override
  String get exAlternatives => 'Alternativas';

  @override
  String get exNotes => 'Minhas notas';

  @override
  String get exAddNote => 'Adicionar nota';

  @override
  String get exEditNote => 'Editar nota';

  @override
  String get exNoteHint => 'Altura do banco, pegada, no que prestar atenção…';

  @override
  String get exNoNotes =>
      'Guarde aqui os ajustes da máquina, a pegada e as dicas para a próxima vez.';

  @override
  String get exNoteEdited => 'editada';

  @override
  String get exDeleteNote => 'Excluir nota';

  @override
  String exShowAllNotes(int count) {
    return 'Mostrar todas ($count)';
  }

  @override
  String get exShowLess => 'Mostrar menos';

  @override
  String get exRecords => 'Recordes';

  @override
  String get exRecordWeight => 'Maior peso';

  @override
  String get exRecordOneRm => '1RM est.';

  @override
  String get exRecordReps => 'Mais reps';

  @override
  String get exRecordVolume => 'Melhor volume';

  @override
  String get exProgress => 'Progresso';

  @override
  String get exChartOneRm => '1RM est.';

  @override
  String get exChartTopSet => 'Melhor série';

  @override
  String get exChartVolume => 'Volume';

  @override
  String get exChartNeedsData =>
      'Treine mais uma vez e a tendência aparece aqui.';

  @override
  String get exChartNoData => 'Nenhum peso registrado ainda.';

  @override
  String get exHistory => 'Histórico';

  @override
  String get exNoHistoryTitle => 'Ainda não treinado';

  @override
  String get exNoHistoryBody =>
      'Quando você registrar este exercício, todas as séries aparecem aqui.';

  @override
  String get histViewWorkouts => 'Treinos';

  @override
  String get histViewCalendar => 'Calendário';

  @override
  String get histViewProgress => 'Progresso';

  @override
  String get histThisWeek => 'Esta semana';

  @override
  String get histThisMonth => 'Este mês';

  @override
  String get histTotal => 'Total';

  @override
  String histRecords(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count recordes',
      one: '$count recorde',
    );
    return '$_temp0';
  }

  @override
  String get histUnfinished => 'Não finalizado';

  @override
  String get histEmptyTitle => 'Nenhum treino ainda';

  @override
  String get histEmptyBody =>
      'Cada treino que você finaliza aparece aqui, com as séries, os recordes e seu progresso ao longo do tempo.';

  @override
  String get histEmptyImport => 'Importar treinos antigos';

  @override
  String get histNoWorkoutThatDay => 'Nenhum treino neste dia.';

  @override
  String get histPrevMonth => 'Mês anterior';

  @override
  String get histNextMonth => 'Próximo mês';

  @override
  String get histTrainingDays => 'Dias de treino';

  @override
  String get histPerWeek => 'Dias por semana';

  @override
  String get histStreak => 'Semanas seguidas';

  @override
  String get histExercisesTrained => 'Exercícios';

  @override
  String get histWeeklyVolume => 'Volume semanal';

  @override
  String get histWeeklyVolumeSub => 'Peso × reps, últimas 12 semanas';

  @override
  String get histConsistency => 'Constância';

  @override
  String get histConsistencySub => 'Dias de treino por semana';

  @override
  String histDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dias',
      one: '$count dia',
    );
    return '$_temp0';
  }

  @override
  String get histMuscleSets => 'Séries por grupo muscular';

  @override
  String get histRangeThisWeek => 'Esta semana';

  @override
  String get histRangeLastWeek => 'Semana passada';

  @override
  String get histRangeFourWeeks => '4 semanas';

  @override
  String get histMuscleFourWeeksSub =>
      'Média por semana nas últimas quatro semanas';

  @override
  String get histMuscleNone => 'Nenhuma série neste período.';

  @override
  String get actTitle => 'Atividade';

  @override
  String get actWorkouts => 'Treinos';

  @override
  String get actPerWeek => 'Por semana';

  @override
  String get actCurrentRun => 'Sequência atual';

  @override
  String get actLongestRun => 'Maior sequência';

  @override
  String actWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'semanas seguidas',
      one: 'semana seguida',
    );
    return '$_temp0';
  }

  @override
  String get actYearEmpty => 'Nenhum treino neste ano.';

  @override
  String get actTapDay => 'Toque em um dia do mapa para ver os treinos dele.';

  @override
  String actDaySets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count séries de trabalho',
      one: '$count série de trabalho',
    );
    return '$_temp0';
  }

  @override
  String get actOlderYear => 'Ano anterior';

  @override
  String get actNewerYear => 'Ano seguinte';

  @override
  String get actLegendHint => 'Cor por séries de trabalho';

  @override
  String get actLegendFewer => 'Menos';

  @override
  String get actLegendMore => 'Mais';

  @override
  String actCardYear(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count treinos neste ano',
      one: '$count treino neste ano',
    );
    return '$_temp0';
  }

  @override
  String actCardRun(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count semanas seguidas',
      one: '$count semana seguida',
      zero: 'Nenhuma sequência de semanas em curso',
    );
    return '$_temp0';
  }

  @override
  String get volTitle => 'Volume muscular';

  @override
  String get volRangeCustom => 'Outro';

  @override
  String get volAveragePerWeek => 'média por semana';

  @override
  String get volMuscles => 'Músculos';

  @override
  String get volSetsPerWeek => 'séries por semana · vs. antes';

  @override
  String get volRangeHint =>
      'A faixa clara marca de 10 a 20 séries por semana, onde fica muita gente que quer fazer um músculo crescer. É um guia, não um veredito: o que serve para você depende do seu treino.';

  @override
  String get volNotTrained => 'Não treinados neste período';

  @override
  String get volHowTitle => 'Como as séries são contadas';

  @override
  String get volHowBody =>
      'Uma série de trabalho conta como uma série para os músculos principais do exercício e como meia série para os músculos que ajudam. Drop sets e outras séries que continuam a anterior contam metade; aquecimentos não contam. Uma série até a falha conta como qualquer outra.';

  @override
  String get volLegendUnit => 'séries por semana';

  @override
  String volSourcesTotal(String sets) {
    return '$sets séries neste período';
  }

  @override
  String get volSourcesNone => 'Nada treinou este músculo neste período.';

  @override
  String get volSourcesExercises => 'Exercícios';

  @override
  String get volSourcesWorkouts => 'Treinos';

  @override
  String volSets(String sets) {
    return '$sets séries';
  }

  @override
  String get volCardNone => 'Nenhuma série nesta semana ainda.';

  @override
  String volCardTop(String muscles) {
    return 'Esta semana: $muscles';
  }

  @override
  String get histDuration => 'Duração';

  @override
  String get histSetsLabel => 'Séries';

  @override
  String get histVolume => 'Volume';

  @override
  String get histRecordsLabel => 'Recordes';

  @override
  String get histEditWorkout => 'Editar treino';

  @override
  String get histDeleteWorkout => 'Excluir treino';

  @override
  String get histDeleteTitle => 'Excluir este treino?';

  @override
  String histDeleteBody(int sets) {
    return 'Todas as séries registradas nele ($sets) também são excluídas. Não dá para desfazer.';
  }

  @override
  String get histNotFound => 'Este treino não está mais aqui.';

  @override
  String get histNoteThatDay => 'Nota daquele dia';

  @override
  String get histWorkoutDeleted => 'Treino excluído';

  @override
  String get tabExercises => 'Exercícios';

  @override
  String get effortRir => 'RIR';

  @override
  String get effortRpe => 'RPE';

  @override
  String rpeTarget(String rpe) {
    return 'RPE $rpe';
  }

  @override
  String get editRpeTooltip => 'Alvo de esforço (RPE)';

  @override
  String get editRpeNone => 'Sem RPE';

  @override
  String get editRpeNoneLong => 'Sem alvo de RPE';

  @override
  String get editRpeFailure => 'RPE 10 · até a falha';

  @override
  String tipDeloadBannerRpe(String rpe) {
    return 'Deload · RPE $rpe no máximo. Pegue mais leve hoje.';
  }

  @override
  String get genRpe => 'Alvos de RPE';

  @override
  String get smartTitle => 'Treino inteligente';

  @override
  String get smartTodayCard => 'O que treinar hoje?';

  @override
  String get smartTodayCardBody =>
      'Uma sessão para sua academia, objetivo e recuperação';

  @override
  String get smartChoice => 'Hoje';

  @override
  String get smartChoiceAuto => 'Recomendado';

  @override
  String get smartChoiceMuscles => 'Escolher músculos';

  @override
  String get smartMusclesTitle => 'Músculos para treinar';

  @override
  String get smartMusclesDone => 'Pronto';

  @override
  String get smartMusclesNone => 'Nenhum escolhido';

  @override
  String smartMusclesMore(String names, int count) {
    return '$names +$count';
  }

  @override
  String smartWhyAuto(String day) {
    return 'Recomendado: $day. Músculos descansados com mais por fazer nesta semana';
  }

  @override
  String smartWhySplit(String day) {
    return 'Seu dia da divisão: $day';
  }

  @override
  String get smartWhyMuscles => 'Os músculos que você escolheu';

  @override
  String smartTargetShort(int percent, int sets, int target) {
    return '$percent% · $sets/$target séries';
  }

  @override
  String get smartTargetLegend =>
      '% recuperado · séries de trabalho nesta semana da meta semanal';

  @override
  String smartEstimate(int minutes, int available) {
    return 'cerca de $minutes de $available min';
  }

  @override
  String get smartSupersets =>
      'Exercícios em pares de superset para caber no tempo';

  @override
  String smartLoad(String weight, String unit) {
    return '$weight $unit';
  }

  @override
  String get smartLoadProgression => 'próximo passo';

  @override
  String get smartLoadMax => 'da sua melhor série';

  @override
  String get smartLoadRelated => 'de um exercício parecido';

  @override
  String get smartLoadStarter => 'primeira vez, comece leve';

  @override
  String smartFirstNote(String weight) {
    return 'Primeira vez: comece por volta de $weight e ache um peso que deixe duas reps em reserva.';
  }

  @override
  String get smartActions => 'Opções do exercício';

  @override
  String smartSupersetTag(String group) {
    return 'Superset $group';
  }

  @override
  String get smartActionSets => 'Mudar séries';

  @override
  String get smartActionUp => 'Mover para cima';

  @override
  String get smartActionDown => 'Mover para baixo';

  @override
  String get smartActionLess => 'Recomendar menos';

  @override
  String get smartActionNever => 'Não recomendar mais';

  @override
  String get smartSetsTitle => 'Séries de trabalho';

  @override
  String get smartAdd => 'Adicionar exercício';

  @override
  String get smartSaveRoutine => 'Salvar como rotina';

  @override
  String get smartSaved => 'Salvo nas suas rotinas';

  @override
  String smartLessDone(String name) {
    return '$name vai aparecer com menos frequência';
  }

  @override
  String smartNeverDone(String name) {
    return '$name não será mais recomendado';
  }

  @override
  String get smartConditioning => 'Condicionamento';

  @override
  String smartConditioningLine(int minutes) {
    return '$minutes min de cardio para terminar';
  }

  @override
  String get smartCardioWarmUp => 'Cardio de aquecimento';

  @override
  String smartCardioWarmUpLine(int minutes) {
    return '$minutes min leves antes da musculação';
  }

  @override
  String get smartCardioZone2 => 'Bloco de zona 2';

  @override
  String smartCardioZone2Line(int minutes) {
    return '$minutes min leves em zona 2 para terminar';
  }

  @override
  String get smartCardioAdd => 'Adicionar cardio';

  @override
  String get smartCardioChoose => 'Cardio neste treino';

  @override
  String get smartCardioAuto => 'Sugerido para seu objetivo';

  @override
  String get smartCardioAutoHint =>
      'Escolhido pelo seu objetivo e pelo tempo que você tem';

  @override
  String get smartCardioWarmUpHint =>
      'Alguns minutos leves antes do primeiro exercício';

  @override
  String get smartCardioFinisherHint =>
      'Curto e intenso depois da musculação; poupa pernas cansadas';

  @override
  String get smartCardioZone2Hint =>
      '15 a 20 minutos leves para resistência e perda de gordura';

  @override
  String get smartCardioNone => 'Sem cardio';

  @override
  String get smartAdaptedTitle =>
      'Dia do programa de hoje, adaptado a esta academia';

  @override
  String smartAdaptedBody(String day, String program, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count exercícios trocados',
      one: '$count exercício trocado',
    );
    return '$day de $program: os mesmos músculos e séries, $_temp0 pelo que esta academia tem.';
  }

  @override
  String smartAdaptedPaused(String day, String program) {
    return '$day de $program: seu programa está pausado, então o dia vale como um treino avulso.';
  }

  @override
  String smartAdaptedSwap(String from, String to) {
    return '$from → $to';
  }

  @override
  String get smartAdaptedStart => 'Começar dia adaptado';

  @override
  String get smartProfileHint =>
      'Defina seu objetivo e experiência para sessões melhores';

  @override
  String smartGoal(String goal) {
    return 'Objetivo: $goal';
  }

  @override
  String smartWorkoutName(String title) {
    return 'Inteligente · $title';
  }

  @override
  String get profileTitle => 'Perfil de treino';

  @override
  String get profileGoal => 'Objetivo';

  @override
  String get profileGoalLoseFat => 'Perder gordura';

  @override
  String get profileGoalGeneralFitness => 'Condicionamento geral';

  @override
  String get profileGoalBuildMuscle => 'Ganhar massa';

  @override
  String get profileGoalGetStronger => 'Ficar mais forte';

  @override
  String get profileLevel => 'Experiência';

  @override
  String get profileLevelBeginner => 'Iniciante';

  @override
  String get profileLevelIntermediate => 'Intermediário';

  @override
  String get profileLevelAdvanced => 'Avançado';

  @override
  String get profileDays => 'Dias por semana';

  @override
  String get profileMinutes => 'Sessão habitual';

  @override
  String get profileSplit => 'Divisão';

  @override
  String get profileSplitAuto => 'Auto';

  @override
  String get profileSplitFullBody => 'Corpo inteiro';

  @override
  String get profileSplitUpperLower => 'Superior / inferior';

  @override
  String get profileSplitPushPullLegs => 'Empurrar / puxar / pernas';

  @override
  String profileSplitAutoHint(String split, int days) {
    return 'Auto treina $split com $days dias por semana';
  }

  @override
  String get profileRir => 'Alvos de esforço nas séries de trabalho';

  @override
  String get profileRirHint =>
      'As séries de trabalho recebem um alvo de RIR (ou RPE). Os aquecimentos, nunca.';

  @override
  String get profileVariety => 'Variedade de exercícios';

  @override
  String get profileVarietyLow => 'Baixa';

  @override
  String get profileVarietyMedium => 'Média';

  @override
  String get profileVarietyHigh => 'Alta';

  @override
  String get profileVarietyHint =>
      'Baixa mantém seus exercícios de sempre; alta muda os exercícios de uma sessão para outra';

  @override
  String get profileExercises => 'Preferências de exercícios';

  @override
  String get profileExercisesEmpty =>
      'Marque exercícios no treino Inteligente: favorito, menos vezes ou nunca.';

  @override
  String get profilePrefFavorite => 'Favorito';

  @override
  String get profilePrefLess => 'Menos vezes';

  @override
  String get profilePrefNever => 'Nunca';

  @override
  String get profilePrefClear => 'Sem preferência';

  @override
  String get profileSettingsGroup => 'Treino';

  @override
  String profileSettingsSubtitle(String goal, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days dias',
      one: '$days dia',
    );
    return '$goal · $_temp0 por semana';
  }

  @override
  String get settingsDistanceUnit => 'Unidade de distância';

  @override
  String get settingsDistanceKm => 'Quilômetros (km)';

  @override
  String get settingsDistanceMi => 'Milhas (mi)';

  @override
  String get settingsWeightStep => 'Passo dos pesos sugeridos';

  @override
  String get settingsWeightStepUsual => 'Automático';

  @override
  String get settingsWeightStepHint =>
      'Os pesos sugeridos (aquecimentos, progressão, treinos Inteligentes, relógio) são arredondados para este passo, então com 1 kg nunca aparece 17,5 kg. Automático usa os pesos da sua academia, senão suas anilhas, senão 2,5 kg (5 lb). Os pesos listados na sua academia continuam prevalecendo. Você sempre pode digitar qualquer peso, e seu registro nunca muda.';

  @override
  String get settingsDistanceHint =>
      'As distâncias são sempre guardadas em metros. Até você escolher uma unidade, ela segue a unidade de peso.';

  @override
  String get settingsTrackEffort => 'Acompanhar esforço (RIR/RPE)';

  @override
  String get settingsTrackEffortOn =>
      'As séries de trabalho perguntam as reps em reserva onde o plano define um alvo.';

  @override
  String get settingsTrackEffortOff =>
      'Sem coluna, alvos ou perguntas de esforço, aqui ou no relógio. O progresso vai por reps e peso. O esforço que você já registrou continua salvo.';

  @override
  String get planEffortLabel => 'Acompanhamento de esforço (RIR/RPE)';

  @override
  String get planEffortSetting => 'Como nos Ajustes';

  @override
  String get planEffortOn => 'Ativado';

  @override
  String get planEffortOff => 'Desativado';

  @override
  String get planEffortSettingOnHelp =>
      'Segue os Ajustes, onde o acompanhamento de esforço está ativado.';

  @override
  String get planEffortSettingOffHelp =>
      'Segue os Ajustes, onde o acompanhamento de esforço está desativado.';

  @override
  String get planEffortOnHelp =>
      'As séries de trabalho mostram e pedem o esforço aqui, seja qual for a opção nos Ajustes.';

  @override
  String get planEffortOffHelp =>
      'Sem alvos ou perguntas de esforço aqui; o progresso vai por reps e peso. Os alvos já definidos continuam salvos.';

  @override
  String get settingsEffortScale => 'Escala de esforço';

  @override
  String get settingsEffortRir => 'RIR';

  @override
  String get settingsEffortRpe => 'RPE';

  @override
  String get settingsEffortHint =>
      'RIR conta as reps que sobraram em reserva; RPE dá uma nota de esforço até 10: RPE é 10 menos RIR, então RIR 2 é RPE 8. Trocar só muda como o esforço é mostrado e digitado, nunca seu registro.';

  @override
  String get columnTime => 'Tempo';

  @override
  String cardioPace(String pace, String unit) {
    return '$pace /$unit';
  }

  @override
  String cardioSpeed(String speed, String unit) {
    return '$speed $unit/h';
  }

  @override
  String get cardioTimeHint => 'mm:ss';

  @override
  String get stopwatchStart => 'Iniciar cronômetro';

  @override
  String get stopwatchStop => 'Parar cronômetro';

  @override
  String get inputCardio => 'Cardio';

  @override
  String get inputDistance => 'Tempo + distância';

  @override
  String get exMeasureDistance => 'Tempo e distância';

  @override
  String get exMeasureDistanceHelp =>
      'Cardio como corrida, pedal ou remo; o ritmo e a velocidade são calculados para você.';

  @override
  String get editCardioTimeHint => 'Tempo, ex.: 20:00';

  @override
  String editDistanceHint(String unit) {
    return 'Distância ($unit)';
  }

  @override
  String get exRecordDistance => 'Maior distância';

  @override
  String get exRecordDuration => 'Maior tempo';

  @override
  String get exRecordPace => 'Melhor ritmo';

  @override
  String get exChartDistance => 'Distância';

  @override
  String get exChartDuration => 'Tempo';

  @override
  String get exChartPace => 'Ritmo';

  @override
  String get exChartNoCardio => 'Nenhum tempo ou distância registrado ainda.';

  @override
  String get summaryDistance => 'Distância';

  @override
  String get summaryCardioTime => 'Tempo de cardio';

  @override
  String get histDistance => 'Distância';

  @override
  String get webToolsTitle => 'MCP e API';

  @override
  String get webToolsSubtitle =>
      'Conecte um assistente ou crie uma chave de API, na web';

  @override
  String get webToolsFailed =>
      'A página web não abriu. Tente de novo quando estiver on-line.';

  @override
  String get cardioTitle => 'Cardio';

  @override
  String get cardioTodayTitle => 'Cardio de hoje';

  @override
  String get cardioWeekTitle => 'Esta semana';

  @override
  String get cardioProgressTitle => 'Progresso no cardio';

  @override
  String get cardioStartSession => 'Começar sessão';

  @override
  String get cardioOptional => 'Opcional';

  @override
  String get cardioSettingsTitle => 'Ajustes de cardio';

  @override
  String get cardioSettingsOpen => 'Ajustes de cardio';

  @override
  String cardioSessionTitle(String type, String modality) {
    return '$type · $modality';
  }

  @override
  String cardioMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String get cardioModRun => 'Corrida ao ar livre';

  @override
  String get cardioModTreadmill => 'Esteira';

  @override
  String get cardioModRowing => 'Remo ergométrico';

  @override
  String get cardioModBike => 'Bicicleta ergométrica';

  @override
  String get cardioModAirBike => 'Air bike';

  @override
  String get cardioModElliptical => 'Elíptico';

  @override
  String get cardioModStairs => 'Escada';

  @override
  String get cardioModSkiErg => 'Ski erg';

  @override
  String get cardioModJumpRope => 'Corda';

  @override
  String get cardioModWalk => 'Caminhada';

  @override
  String get cardioTypeEasy => 'Leve';

  @override
  String get cardioTypeLong => 'Longo';

  @override
  String get cardioTypeTempo => 'Ritmado';

  @override
  String get cardioTypeIntervals => 'Intervalado';

  @override
  String get cardioTypeHills => 'Subidas';

  @override
  String get cardioTypeHiit => 'HIIT';

  @override
  String get cardioTypeRecoveryWalk => 'Caminhada regenerativa';

  @override
  String get cardioTypeRunWalk => 'Corrida/caminhada';

  @override
  String get cardioSegWarmup => 'Aquecimento';

  @override
  String get cardioSegSteady => 'Constante';

  @override
  String get cardioSegWork => 'Forte';

  @override
  String get cardioSegRecovery => 'Descanso';

  @override
  String get cardioSegCooldown => 'Desaquecimento';

  @override
  String get cardioSegRun => 'Correr';

  @override
  String get cardioSegWalk => 'Caminhar';

  @override
  String cardioEffort(int effort) {
    return 'Esforço $effort/10';
  }

  @override
  String cardioZone(int zone) {
    return 'Zona $zone';
  }

  @override
  String cardioIncline(String incline) {
    return '$incline% de inclinação';
  }

  @override
  String cardioRepeats(int count, String what) {
    return '$count × $what';
  }

  @override
  String get cardioWhyHard => 'Falta uma sessão forte nesta semana.';

  @override
  String get cardioWhyEasy => 'O trabalho aeróbico leve constrói sua base.';

  @override
  String get cardioWhyLegs =>
      'Suas pernas ainda estão cansadas da musculação, então hoje é leve e as poupa.';

  @override
  String get cardioWhyBeforeKey =>
      'Uma atividade importante está chegando, então hoje é leve e poupa suas pernas.';

  @override
  String get cardioWhyPlanned => 'Está no seu plano de hoje.';

  @override
  String get cardioWhyAfterHard => 'Ontem foi forte, então hoje é leve.';

  @override
  String get cardioWhyWeekDone =>
      'O cardio desta semana está feito. Este é extra.';

  @override
  String get cardioWhyRunWalk =>
      'O próximo passo do seu plano de corrida/caminhada.';

  @override
  String get cardioPacesOwn => 'Ritmos dos seus resultados recentes';

  @override
  String get cardioPacesDefault =>
      'Ritmos de iniciante até você registrar uma corrida';

  @override
  String get cardioByEffort =>
      'Vá pelo esforço: registre uma sessão com distância para ter ritmos';

  @override
  String cardioWeekSessions(int done, int total) {
    return '$done de $total sessões';
  }

  @override
  String cardioWeekMinutes(int done, int total) {
    return '$done de $total min';
  }

  @override
  String cardioWeekStreak(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count semanas seguidas antes desta',
      one: '$count semana seguida antes desta',
      zero: 'Primeira semana',
    );
    return '$_temp0';
  }

  @override
  String get cardioMixHard => 'Forte';

  @override
  String get cardioMixEasy => 'Leve';

  @override
  String get cardioTrainOn => 'Treinar em';

  @override
  String get cardioSuggested => 'Sugerido';

  @override
  String get cardioGoal => 'Objetivo';

  @override
  String get cardioGoalLoseFat => 'Perder gordura';

  @override
  String get cardioGoalFitness => 'Condicionamento geral';

  @override
  String get cardioGoalMuscle => 'Ganhar massa';

  @override
  String get cardioGoalStrength => 'Ficar mais forte';

  @override
  String get cardioFocus => 'Corrida';

  @override
  String get cardioFocusKeepFit => 'Manter a forma';

  @override
  String get cardioFocusBeginner => 'Começar a correr';

  @override
  String get cardioFocus5k => '5 km';

  @override
  String get cardioFocus10k => '10 km';

  @override
  String get cardioFavouriteAny => 'Qualquer';

  @override
  String get cardioActivitiesIDo => 'Atividades que eu faço';

  @override
  String get cardioActivitiesIDoLine =>
      'Só estas são sugeridas e planejadas. Você ainda pode começar qualquer outra por conta própria.';

  @override
  String get cardioActivitiesAll => 'Todas';

  @override
  String cardioActivitiesAllBut(String name) {
    return 'Todas menos $name';
  }

  @override
  String cardioActivitiesCount(int done, int all) {
    return '$done de $all';
  }

  @override
  String get cardioSettingsRowAll => 'Todas as atividades';

  @override
  String cardioSettingsRowCount(int done, int all) {
    return '$done de $all atividades';
  }

  @override
  String get cardioSave => 'Salvar';

  @override
  String cardioSegmentOf(int index, int total) {
    return 'Segmento $index de $total';
  }

  @override
  String cardioNextSegment(String what) {
    return 'Próximo: $what';
  }

  @override
  String get cardioLastSegment => 'Último segmento';

  @override
  String get cardioTimerStart => 'Começar';

  @override
  String get cardioTimerPause => 'Pausar';

  @override
  String get cardioTimerResume => 'Retomar';

  @override
  String get cardioTimerNext => 'Próximo';

  @override
  String get cardioTimerDone => 'Todos os segmentos feitos';

  @override
  String cardioTimerLeft(String time) {
    return 'faltam $time';
  }

  @override
  String cardioTimerGo(String distance) {
    return 'Faça $distance';
  }

  @override
  String get cardioDetails => 'Detalhes';

  @override
  String get cardioDetailsTitle => 'Detalhes do cardio';

  @override
  String get cardioDetailsFor => 'Para';

  @override
  String get cardioWholeSession => 'Sessão inteira';

  @override
  String cardioSegmentNumber(int index) {
    return 'Segmento $index';
  }

  @override
  String get cardioInclineField => 'Inclinação %';

  @override
  String get cardioLevelField => 'Nível';

  @override
  String get cardioCadenceField => 'Cadência';

  @override
  String get cardioStrokeRateField => 'Remadas/braçadas por min';

  @override
  String get cardioHeartRateField => 'Freq. cardíaca média';

  @override
  String get cardioCaloriesField => 'Calorias';

  @override
  String get cardioDetailsSaved => 'Detalhes salvos';

  @override
  String get cardioStatsTime => 'Tempo por semana';

  @override
  String get cardioStatsDistance => 'Distância por semana';

  @override
  String get cardioStatsPace => 'Ritmo';

  @override
  String get cardioStatsBest => 'Melhores marcas';

  @override
  String get cardioStatsLongest => 'Mais longa';

  @override
  String get cardioStatsFarthest => 'Maior distância';

  @override
  String get cardioStatsByModality => 'Por tipo';

  @override
  String cardioStatsSessions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sessões',
      one: '$count sessão',
    );
    return '$_temp0';
  }

  @override
  String get cardioNoHistory => 'Nenhum cardio ainda';

  @override
  String get cardioNoHistoryBody =>
      'Faça a sessão de hoje e seu progresso aparece aqui.';

  @override
  String cardioHistoryCardLine(int minutes) {
    return '$minutes min de cardio nesta semana';
  }

  @override
  String get cardioHistoryCardNone => 'Nenhum cardio nesta semana ainda';

  @override
  String cardioDistanceLabel(String distance) {
    return '$distance';
  }

  @override
  String get cardioHalfMarathon => 'Meia maratona';

  @override
  String get cardioStartFailed => 'Não foi possível começar a sessão';

  @override
  String get cardioModSwim => 'Natação';

  @override
  String get cardioModCycle => 'Pedal ao ar livre';

  @override
  String get cardioModHike => 'Trilha';

  @override
  String get cardioModOther => 'Outra atividade';

  @override
  String get cardioPacesDefaultSwim =>
      'Ritmos de iniciante até você registrar uma sessão de natação';

  @override
  String get cardioElevationField => 'Ganho de elevação (m)';

  @override
  String get cardioPoolField => 'Tamanho da piscina (m)';

  @override
  String get cardioLapsField => 'Piscinas';

  @override
  String get cardioStrokeField => 'Nado';

  @override
  String get cardioEffortField => 'Esforço (1–10)';

  @override
  String get cardioStrokeFreestyle => 'Crawl';

  @override
  String get cardioStrokeBreaststroke => 'Peito';

  @override
  String get cardioStrokeBackstroke => 'Costas';

  @override
  String get cardioStrokeButterfly => 'Borboleta';

  @override
  String get cardioStrokeMixed => 'Misto';

  @override
  String get cardioLogSession => 'Registrar uma sessão';

  @override
  String get cardioLogTitle => 'Registrar uma sessão';

  @override
  String get cardioLogActivity => 'Atividade';

  @override
  String get cardioLogName => 'O que você fez?';

  @override
  String get cardioLogNameHint => 'Futebol, tênis, ioga, escalada…';

  @override
  String get cardioLogTime => 'Tempo (minutos ou 1:05:00)';

  @override
  String cardioLogDistance(String unit) {
    return 'Distância ($unit)';
  }

  @override
  String get cardioLogToday => 'Hoje';

  @override
  String get cardioLogYesterday => 'Ontem';

  @override
  String get cardioLogMissing => 'Digite quanto tempo levou.';

  @override
  String get cardioLogNameMissing => 'Dê um nome à atividade.';

  @override
  String cardioLogSaved(String name) {
    return 'Registrado: $name';
  }

  @override
  String get cardioLogFailed =>
      'Não foi possível registrar a sessão. Tente de novo.';

  @override
  String get tipDeloadBannerPlain => 'Deload · pegue mais leve hoje.';

  @override
  String tipIntroBanner(String rir) {
    return 'Semana de introdução · RIR $rir ou mais. Fique bem longe da falha.';
  }

  @override
  String tipIntroBannerRpe(String rpe) {
    return 'Semana de introdução · RPE $rpe no máximo. Fique bem longe da falha.';
  }

  @override
  String get tipIntroBannerPlain =>
      'Semana de introdução · fique bem longe da falha.';

  @override
  String get tipIntro => 'semana de introdução, sem aumento';

  @override
  String rirAtLeast(String rir) {
    return 'RIR $rir+';
  }

  @override
  String rpeAtMost(String rpe) {
    return 'RPE ≤$rpe';
  }

  @override
  String get weekKindTitle => 'Tipo de semana';

  @override
  String get weekKindNormal => 'Normal';

  @override
  String get weekKindIntro => 'Introdução';

  @override
  String get weekKindDeload => 'Deload';

  @override
  String get weekKindNormalHelp =>
      'Treine nos alvos de esforço do plano. O progresso é acompanhado.';

  @override
  String get weekKindIntroHelp =>
      'Uma primeira semana leve. Fique bem abaixo do alvo de esforço; nada conta como falha e os pesos não sobem.';

  @override
  String get weekKindDeloadHelp =>
      'Uma semana mais leve para recuperar. Os pesos caem; nada conta como falha nem como retrocesso.';

  @override
  String get weekKindLooksLighter =>
      'Os alvos desta semana são mais leves que os da anterior. É um deload?';

  @override
  String weekKindThisWeek(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Este ciclo',
      'other': 'Esta semana',
    });
    return '$_temp0';
  }

  @override
  String get historyIntroWeekNote =>
      'Feito em uma semana de introdução: não conta como progresso.';

  @override
  String get historyDeloadWeekNote =>
      'Feito em uma semana de deload: não conta como progresso.';

  @override
  String weeklyProgressEasy(String kind) {
    return 'Semana: $kind';
  }

  @override
  String get editLoggedSet => 'Editar série';

  @override
  String get gpsTrack => 'Acompanhar com GPS';

  @override
  String get gpsTrackWhy =>
      'Mede a distância e desenha seu trajeto. Sua localização é lida só enquanto esta sessão grava, e o trajeto fica neste celular.';

  @override
  String get gpsAskFailed =>
      'É preciso acesso à localização para acompanhar com GPS.';

  @override
  String get gpsDenied =>
      'O acesso à localização está desativado para o Sore Today. Permita nos Ajustes ou registre a distância manualmente.';

  @override
  String get gpsReduced =>
      'A Localização Precisa está desativada, então o trajeto sairia muito errado. Ative nos Ajustes ou registre a distância manualmente.';

  @override
  String get gpsServicesOff =>
      'Os Serviços de Localização estão desativados neste celular. Ative nos Ajustes ou registre a distância manualmente.';

  @override
  String get gpsNoBackground =>
      'Este celular não grava o trajeto com a tela bloqueada. Mantenha o Sore Today aberto ou registre a distância manualmente.';

  @override
  String get gpsLost =>
      'O GPS parou: o acesso à localização foi desativado. Registre o resto manualmente.';

  @override
  String get gpsOpenSettings => 'Abrir Ajustes';

  @override
  String get gpsByHand => 'Registrar manualmente';

  @override
  String get gpsAutoPause => 'Pausar sozinho quando você parar';

  @override
  String get gpsAutoPaused => 'Pausa automática';

  @override
  String get gpsWaiting => 'Aguardando o GPS…';

  @override
  String get gpsWeak => 'Sinal de GPS fraco';

  @override
  String get gpsOk => 'GPS';

  @override
  String get gpsDistance => 'Distância';

  @override
  String get gpsMovingTime => 'Tempo em movimento';

  @override
  String get gpsPace => 'Ritmo';

  @override
  String get gpsAvgPace => 'Ritmo médio';

  @override
  String get gpsSpeed => 'Velocidade';

  @override
  String get gpsAvgSpeed => 'Vel. média';

  @override
  String get gpsClimb => 'Subida';

  @override
  String gpsMeters(int meters) {
    return '$meters m';
  }

  @override
  String gpsToGo(String distance) {
    return 'faltam $distance';
  }

  @override
  String get gpsNotificationTitle => 'Gravando seu trajeto';

  @override
  String get gpsNotificationText =>
      'O Sore Today está usando o GPS na sua atividade.';

  @override
  String get gpsRoute => 'Trajeto';

  @override
  String get gpsSplits => 'Parciais';

  @override
  String gpsSplitKm(int number) {
    return 'Km $number';
  }

  @override
  String gpsSplitMile(int number) {
    return 'Milha $number';
  }

  @override
  String get gpsRoutesTitle => 'Trajetos de GPS';

  @override
  String gpsRoutesHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count trajetos neste celular',
      one: '$count trajeto neste celular',
      zero: 'Nenhum trajeto neste celular',
    );
    return '$_temp0. Só distância, tempo, subida e parciais são sincronizados.';
  }

  @override
  String get gpsDeleteRoutes => 'Excluir todos os trajetos';

  @override
  String get gpsDeleteRoutesBody =>
      'Os mapas das suas atividades são excluídos deste celular para sempre. A distância, o tempo, a subida e as parciais ficam no histórico.';

  @override
  String get gpsRoutesInBackup => 'Incluir trajetos nos backups';

  @override
  String get gpsRoutesInBackupHint =>
      'Desativado: o backup guarda distância, tempo, subida e parciais, não por onde você passou.';

  @override
  String get heartRateTitle => 'Frequência cardíaca';

  @override
  String get heartZonesTitle => 'Zonas de frequência cardíaca';

  @override
  String get heartZonesAutomatic => 'Automáticas';

  @override
  String get heartZonesManual => 'Suas';

  @override
  String get heartZonesUnknown => 'Ainda desconhecidas';

  @override
  String get heartZonesUnknownHint =>
      'Conecte o Apple Health para ter sua frequência cardíaca de repouso e informe seu ano de nascimento ou sua frequência cardíaca máxima.';

  @override
  String heartZonesZone2(String range) {
    return 'Zona 2: $range';
  }

  @override
  String heartZoneName(int zone) {
    return 'Zona $zone';
  }

  @override
  String get heartZonesFrom => 'Calculadas a partir de';

  @override
  String get heartZonesBirthYear => 'Ano de nascimento';

  @override
  String get heartZonesMax => 'Frequência cardíaca máxima';

  @override
  String get heartZonesMaxHint => 'Vazio: estimada pela sua idade.';

  @override
  String get heartZonesOwn => 'Suas próprias zonas';

  @override
  String get heartZonesOwnHint =>
      'Os menores batimentos por minuto das zonas 2 a 5, ex.: 133,146,159,172. Vazio: automáticas.';

  @override
  String get heartZoneAlerts => 'Alertas de zona no Apple Watch';

  @override
  String get heartZoneAlertsHint =>
      'Um toque no pulso após 20 segundos fora da zona-alvo de um segmento.';

  @override
  String get devicesTitle => 'Dispositivos';

  @override
  String get devicesSignalLive => 'Dispositivos: ao vivo';

  @override
  String get devicesSignalTrouble => 'Dispositivos: sem resposta';

  @override
  String get devicesSignalOff => 'Dispositivos: não conectados';

  @override
  String get devicesWatch => 'Apple Watch';

  @override
  String get devicesWatchUses => 'Suas séries e o timer de descanso';

  @override
  String get devicesWatchUsesHeart =>
      'Suas séries, o timer de descanso e a frequência cardíaca';

  @override
  String get devicesStrapUses => 'Frequência cardíaca';

  @override
  String get devicesStrapUsesWatch =>
      'Frequência cardíaca, também no seu relógio';

  @override
  String get devicesLive => 'Ao vivo';

  @override
  String get devicesNotResponding => 'Sem resposta';

  @override
  String get devicesNotRespondingHint =>
      'O app do relógio está fechado, ou o relógio está fora de alcance ou do seu pulso. O que você registrar lá chega quando ele voltar.';

  @override
  String get devicesNotOpen => 'Não aberto';

  @override
  String get devicesNotOpenHint =>
      'Abra o app no relógio para acompanhar este treino por lá.';

  @override
  String get devicesConnecting => 'Conectando…';

  @override
  String get devicesNoHeartRate => 'Sem frequência cardíaca';

  @override
  String get devicesNoHeartRateHint =>
      'Conectado, mas nenhum batimento está chegando. Umedeça os sensores e veja se a cinta está bem justa.';

  @override
  String get devicesLost => 'Conexão perdida';

  @override
  String get devicesLostHint =>
      'Reconecta sozinho. Mantenha a cinta no corpo e perto do celular.';

  @override
  String devicesBpm(int bpm) {
    return '$bpm bpm';
  }

  @override
  String devicesBattery(int percent) {
    return 'Bateria $percent%';
  }

  @override
  String get devicesOpenOnWatch => 'Abrir no relógio';

  @override
  String get devicesOpenAsked => 'Pedimos ao relógio para abrir o treino.';

  @override
  String get devicesOpenFailed => 'Não foi possível alcançar o relógio.';

  @override
  String get devicesStrapSettings => 'Ajustes de frequência cardíaca';

  @override
  String get watchLiveTitle => 'Ao vivo do Apple Watch';

  @override
  String get watchLiveWaiting => 'Aguardando o Apple Watch…';

  @override
  String get watchLivePause => 'Pausar';

  @override
  String get watchLiveResume => 'Retomar';

  @override
  String get watchLiveNext => 'Próximo segmento';

  @override
  String get watchLiveEnd => 'Encerrar';

  @override
  String watchLiveZone(int zone) {
    return 'ZONA $zone';
  }

  @override
  String watchLiveLeft(String amount) {
    return 'faltam $amount';
  }

  @override
  String watchLiveOf(int segment, int segments) {
    return '$segment de $segments';
  }

  @override
  String get watchLivePaused => 'Pausado';

  @override
  String get watchLiveEstimate => 'est.';

  @override
  String get cardioStatsZones => 'Tempo nas zonas de frequência cardíaca';

  @override
  String cardioStatsOnTarget(int percent) {
    return '$percent% do tempo de zona planejado no alvo';
  }

  @override
  String get heartRateSourceTitle => 'Fonte da frequência cardíaca';

  @override
  String get heartRateSourceAutomatic => 'Automática';

  @override
  String get heartRateSourceWatch => 'Apple Watch';

  @override
  String get heartRateSourceStrap => 'Cinta Bluetooth';

  @override
  String get heartRateSourceNone => 'Nenhuma';

  @override
  String heartRateUsingStrap(String strap) {
    return 'Usando $strap; Apple Watch quando a cinta está desligada';
  }

  @override
  String get heartRateUsingWatch =>
      'Usando o Apple Watch; uma cinta pareada aqui tem prioridade';

  @override
  String get heartRateUsingWatchOnly =>
      'Só o Apple Watch, mesmo com uma cinta ligada';

  @override
  String heartRateUsingStrapOnly(String strap) {
    return 'Só $strap; sem frequência cardíaca quando está desligada';
  }

  @override
  String get heartRateNoStrap => 'Pareie uma cinta abaixo';

  @override
  String get heartRateUsingNone => 'Sem frequência cardíaca durante os treinos';

  @override
  String get strapTitle => 'Cinta Bluetooth';

  @override
  String get strapForget => 'Esquecer';

  @override
  String get strapFind => 'Procurar uma cinta';

  @override
  String get strapFindHint =>
      'Polar, Garmin, Wahoo ou qualquer cinta cardíaca padrão';

  @override
  String get strapConnected => 'Conectada';

  @override
  String get strapConnecting => 'Conectando…';

  @override
  String get strapDisconnected => 'Não conectada';

  @override
  String get strapNotUsed => 'Sem uso';

  @override
  String get strapScanFailed =>
      'O Bluetooth está desativado ou não permitido para o Sore Today';

  @override
  String get strapSearching => 'Procurando… coloque a cinta para ela ligar';

  @override
  String get strapTapToPair => 'Toque na sua cinta para parear';

  @override
  String strapSignal(int bars) {
    return 'Sinal $bars/4';
  }

  @override
  String get watchConflictTitle => 'Treino do Apple Watch';

  @override
  String watchConflictBody(String name) {
    return 'Seu relógio começou $name enquanto este celular tinha outro treino aberto. Manter os dois treinos ou colocar as séries do relógio no que está aberto aqui?';
  }

  @override
  String get watchConflictKeepBoth => 'Manter os dois';

  @override
  String get watchConflictMerge => 'Juntar';

  @override
  String get cardioChooseActivity => 'Escolher atividade';

  @override
  String get cardioChooseActivityLine => 'Qualquer atividade, com ou sem meta';

  @override
  String cardioGroupAtGym(String gym) {
    return 'Em $gym';
  }

  @override
  String get cardioGroupMachines => 'Máquinas';

  @override
  String get cardioGroupNoEquipment => 'Sem equipamento';

  @override
  String get cardioGroupElsewhere => 'Não há nesta academia';

  @override
  String get cardioGroupSkipped => 'Fora das suas atividades';

  @override
  String get cardioGroupElsewhereLine =>
      'Oferecidas mesmo assim, para quando você estiver em outro lugar';

  @override
  String get cardioGoalTitle => 'Meta';

  @override
  String get cardioGoalNone => 'Sem meta';

  @override
  String get cardioGoalTime => 'Tempo';

  @override
  String get cardioGoalDistance => 'Distância';

  @override
  String get cardioGoalNoneLine => 'Roda até você encerrar.';

  @override
  String get cardioGoalCustom => 'Outra';

  @override
  String get cardioGoalMinutesField => 'Minutos';

  @override
  String cardioGoalDistanceField(String unit) {
    return 'Distância ($unit)';
  }

  @override
  String get cardioGoalInvalid => 'Digite um número acima de zero.';

  @override
  String get cardioGoalStart => 'Começar';

  @override
  String get cardioGoalUnmeasuredLine =>
      'Nada mede a distância aqui: encerre quando sua máquina mostrar.';

  @override
  String cardioFreeName(String activity, String goal) {
    return '$activity · $goal';
  }

  @override
  String cardioGoalOf(String goal) {
    return 'Meta $goal';
  }

  @override
  String get cardioGoalOpenLive => 'Sem meta: encerre quando quiser';

  @override
  String get cardioGoalReached => 'Meta atingida. Continue ou finalize.';

  @override
  String get cardioGoalElapsed => 'Decorrido';

  @override
  String get cardioTimerFinish => 'Finalizar';

  @override
  String get cardioGoalDone => 'Sessão feita. Finalize o treino para salvar.';

  @override
  String get cardioSuggestedToday => 'Sugerido para hoje';

  @override
  String get cardioActivitiesTitle => 'Começar uma atividade';

  @override
  String get cardioActivitiesLine =>
      'Só vá, defina uma meta ou deixe o app guiar você.';

  @override
  String get cardioMoreActivities => 'Mais atividades';

  @override
  String get cardioFewerActivities => 'Menos atividades';

  @override
  String get cardioWayJustGo => 'Só ir';

  @override
  String get cardioWayGoal => 'Definir meta';

  @override
  String get cardioWayGuided => 'Montar';

  @override
  String get cardioJustGoLine =>
      'Começa agora. O app só mede seu tempo, distância e frequência cardíaca.';

  @override
  String get cardioJustGoLineNoDistance =>
      'Começa agora. O app só mede seu tempo e frequência cardíaca.';

  @override
  String get cardioGoalWayLine =>
      'Mostra quanto falta. Sem ritmo ou zona para manter.';

  @override
  String get cardioGuidedShorter => 'Mais curto';

  @override
  String get cardioGuidedLonger => 'Mais longo';

  @override
  String get cardioIntentFatBurn => 'Queima de gordura';

  @override
  String get cardioIntentEndurance => 'Resistência';

  @override
  String get cardioIntentTempo => 'Ritmado';

  @override
  String get cardioIntentIntervals => 'Intervalado';

  @override
  String cardioRangeBpm(int low, int high) {
    return '$low–$high bpm';
  }

  @override
  String cardioRangeUpTo(int high) {
    return 'Até $high bpm';
  }

  @override
  String cardioRangeFrom(int low) {
    return '$low bpm ou mais';
  }

  @override
  String get cardioTalkFull => 'Dá para falar frases inteiras';

  @override
  String get cardioTalkShort => 'Dá para falar frases curtas';

  @override
  String get cardioTalkFew => 'Só algumas palavras por vez';

  @override
  String get cardioTalkNone => 'Forte demais para falar';

  @override
  String get cardioRangeWordsNote =>
      'Sem uma fonte de frequência cardíaca ou suas zonas, cada faixa é descrita pela sensação.';

  @override
  String cardioGuidedName(String intent, int minutes) {
    return '$intent · $minutes min';
  }

  @override
  String get builderStartFrom => 'Começar de';

  @override
  String get builderTemplateCustom => 'Personalizado';

  @override
  String get builderBlocks => 'Blocos';

  @override
  String builderTotal(String time) {
    return 'Total $time';
  }

  @override
  String get builderAddBlock => 'Adicionar bloco';

  @override
  String get builderIntervalSet => 'Série de intervalos';

  @override
  String builderIntervalTitle(int rounds, String work, String rest) {
    return '$rounds × $work / $rest';
  }

  @override
  String get builderWork => 'Forte';

  @override
  String get builderRest => 'Descanso';

  @override
  String get builderRounds => 'Rodadas';

  @override
  String get builderFewerRounds => 'Menos rodadas';

  @override
  String get builderMoreRounds => 'Mais rodadas';

  @override
  String get builderRestAfterLast => 'Descanso após a última rodada';

  @override
  String get builderByTime => 'Tempo';

  @override
  String get builderByDistance => 'Distância';

  @override
  String get builderTarget => 'Alvo';

  @override
  String builderZone(int zone) {
    return 'Zona $zone';
  }

  @override
  String builderZones(int from, int to) {
    return 'Zonas $from–$to';
  }

  @override
  String builderZoneChip(int zone) {
    return 'Z$zone';
  }

  @override
  String builderZonesChip(int from, int to) {
    return 'Z$from–$to';
  }

  @override
  String get builderDone => 'Pronto';

  @override
  String get builderRemoveBlock => 'Remover bloco';

  @override
  String builderBlockRemoved(String block) {
    return 'Removido: $block';
  }

  @override
  String get builderReorder => 'Arraste para reordenar';

  @override
  String get builderEmpty => 'Adicione um bloco para montar a sessão.';

  @override
  String get builderSaveRoutine => 'Salvar como rotina';

  @override
  String builderRoutineSaved(String name) {
    return 'Salvo nas rotinas: $name';
  }

  @override
  String get builderEditSession => 'Editar sessão';

  @override
  String get builderEditTitle => 'Sessão de cardio';

  @override
  String get builderReadinessLow =>
      'A Prontidão está baixa hoje: Queima de gordura e uma sessão mais curta já estão escolhidas. Qualquer modelo continua valendo.';

  @override
  String get cardioTargetLabel => 'Fique em';

  @override
  String get cardioTargetIn => 'Na faixa';

  @override
  String get cardioTargetBelow => 'Abaixo da faixa: acelere';

  @override
  String get cardioTargetAbove => 'Acima da faixa: alivie';

  @override
  String get cardioTargetNoHeart => 'Sem frequência cardíaca ainda';

  @override
  String cardioSegmentLeft(String time) {
    return 'faltam $time';
  }

  @override
  String get cardioStrokeNotSet => 'Não definido';

  @override
  String get cardioStrokeTitle => 'Nado';

  @override
  String get cardioStatsActivity => 'Atividade';

  @override
  String summaryInRange(String intent, int inRange, int total) {
    return '$intent: $inRange de $total min na faixa';
  }

  @override
  String get pgGoalEyebrow => 'Seu objetivo';

  @override
  String get pgGoalNone => 'Escolha um objetivo';

  @override
  String get pgGoalNoneHint =>
      'O Progresso mostra primeiro o que importa para ele.';

  @override
  String get pgGoalHintBuildMuscle =>
      'Os músculos que crescem e os que estagnam vêm primeiro.';

  @override
  String get pgGoalHintGetStronger =>
      'Seus exercícios principais e a evolução deles vêm primeiro.';

  @override
  String get pgGoalHintLoseFat => 'Peso corporal e força mantida vêm primeiro.';

  @override
  String get pgGoalHintGeneralFitness => 'Constância e cardio vêm primeiro.';

  @override
  String get pgGoalChange => 'Alterar';

  @override
  String get pgGoalPick => 'Escolher';

  @override
  String get pvOverview => 'Visão geral';

  @override
  String get pvHistory => 'Histórico';

  @override
  String get pvFirstTitle => 'Seu progresso aparece aqui';

  @override
  String get pvFirstBody =>
      'Depois de alguns treinos você vê quais músculos crescem, como evoluem seus exercícios principais e suas séries semanais.';

  @override
  String get pvFirstAction => 'Começar seu primeiro treino';

  @override
  String get pvNotEnough => 'Ainda não há dados suficientes';

  @override
  String get pvNotEnoughMuscle =>
      'Um músculo aparece quando os exercícios dele foram feitos nos dois últimos períodos de 4 semanas.';

  @override
  String get pvNotEnoughStrength =>
      'Seus exercícios principais aparecem quando cada um foi feito algumas vezes nos dois últimos períodos de 4 semanas.';

  @override
  String get pvNotEnoughWeight =>
      'Registre seu peso algumas vezes em duas semanas para ver para onde ele vai.';

  @override
  String get pvNotEnoughTraining =>
      'Treine mais algumas semanas para comparar com as anteriores.';

  @override
  String get pvNothingRecent => 'Nenhum treino em 4 semanas';

  @override
  String get pvNothingRecentBody => 'Comece um e seus números continuam daqui.';

  @override
  String get pvMuscleGrowing => 'Você está crescendo';

  @override
  String pvMuscleGrowingBody(int up, int assessed) {
    return 'Mais peso ou reps em $up de $assessed músculos.';
  }

  @override
  String get pvMuscleHolding => 'Mantendo o nível';

  @override
  String pvMuscleHoldingBody(int up, int assessed) {
    return '$up de $assessed músculos subiram; a maioria manteve os números.';
  }

  @override
  String get pvMuscleSlipping => 'Alguns músculos caíram';

  @override
  String pvMuscleSlippingBody(int down, int assessed) {
    return '$down de $assessed músculos caíram. Força mostra quais e por quê.';
  }

  @override
  String get pvStrengthUp => 'Você está ficando mais forte';

  @override
  String pvStrengthUpBody(String change) {
    return 'Seus exercícios principais subiram $change em relação às 4 semanas anteriores.';
  }

  @override
  String get pvStrengthHolding => 'A força está mantida';

  @override
  String pvStrengthHoldingBody(String change) {
    return 'Seus exercícios principais mudaram $change, dentro da variação normal de um dia.';
  }

  @override
  String get pvStrengthDown => 'Seus exercícios caíram';

  @override
  String pvStrengthDownBody(String change) {
    return 'Seus exercícios principais mudaram $change em relação às 4 semanas anteriores.';
  }

  @override
  String get pvLosingKept => 'Perdendo peso, força mantida';

  @override
  String pvLosingKeptBody(String rate) {
    return '$rate por semana, e seus exercícios principais se mantiveram.';
  }

  @override
  String get pvLosingSlipping => 'Perdendo peso, exercícios caindo';

  @override
  String pvLosingSlippingBody(String rate) {
    return '$rate por semana, mas seus exercícios principais caíram.';
  }

  @override
  String get pvLosing => 'Perdendo peso';

  @override
  String pvLosingBody(String rate) {
    return '$rate por semana. Seus exercícios principais aparecem aqui quando houver alguns.';
  }

  @override
  String get pvWeightHolding => 'O peso está estável';

  @override
  String get pvWeightGoingUp => 'O peso está subindo';

  @override
  String pvWeightRateBody(String rate) {
    return '$rate por semana nas últimas 4 semanas.';
  }

  @override
  String get pvTrainingMore => 'Treinando com mais frequência';

  @override
  String get pvTrainingSteady => 'Treinando com constância';

  @override
  String get pvTrainingLess => 'Treinando com menos frequência';

  @override
  String get pvTrainingBody =>
      'Dias de treino das últimas 4 semanas em relação às 4 anteriores.';

  @override
  String pvFigWorkouts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'treinos',
      one: 'treino',
    );
    return '$_temp0';
  }

  @override
  String get pvFigHardSets => 'séries pesadas';

  @override
  String pvFigRecords(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'recordes',
      one: 'recorde',
    );
    return '$_temp0';
  }

  @override
  String get pvFigBodyWeight => 'peso corporal';

  @override
  String get pvFigPerWeek => 'por semana';

  @override
  String get pvWeeklyTitle => 'Dias de treino por semana';

  @override
  String get pvWeeklySub => 'Últimas 8 semanas';

  @override
  String pvWeeklyStreak(int count) {
    return 'Últimas 8 semanas · seguidas: $count';
  }

  @override
  String get pvStrength => 'Força';

  @override
  String pvMusclesUp(int up, int assessed) {
    return '$up de $assessed músculos subiram';
  }

  @override
  String pvBestGain(String muscle, String change) {
    return 'Maior ganho: $muscle $change';
  }

  @override
  String pvMuscleWentDown(String muscle, String change) {
    return 'Queda em $muscle: $change.';
  }

  @override
  String get pvStrengthWindow => 'Últimas 4 semanas em relação às 4 anteriores';

  @override
  String get pvBody => 'Corpo';

  @override
  String get pvNoWeighIns => 'Nenhuma pesagem ainda';

  @override
  String get pvNoWeighInsSub => 'Registre seu peso para ver a tendência';

  @override
  String get pvLogWeight => 'Registrar peso';

  @override
  String pvRateAWeek(String rate) {
    return '$rate por semana';
  }

  @override
  String get pvRateUnknown => 'Mais algumas pesagens mostram a tendência';

  @override
  String get pvCardio => 'Cardio';

  @override
  String pvCardioMinutes(int minutes) {
    return '$minutes min nesta semana';
  }

  @override
  String get pvCardioNone => 'Nenhum cardio nesta semana';

  @override
  String get pvCardioSub => 'Minutos por semana, últimas 8 semanas';

  @override
  String get pvMore => 'Mais';

  @override
  String get pvRecovery => 'Recuperação';

  @override
  String get pvRecoverySub => 'O quanto cada músculo está descansado';

  @override
  String get pvRecords => 'Recordes';

  @override
  String pvRecordsSub(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count nas últimas 4 semanas',
      one: '$count nas últimas 4 semanas',
      zero: 'Nenhum nas últimas 4 semanas',
    );
    return '$_temp0';
  }

  @override
  String get pvRecordsEmpty =>
      'Nenhum recorde ainda. Eles aparecem aqui quando uma série supera a sua melhor.';

  @override
  String get recSearchHint => 'Buscar exercícios';

  @override
  String get recLifts => 'Musculação';

  @override
  String get recCardio => 'Cardio';

  @override
  String recNoMatch(String query) {
    return 'Nenhum recorde corresponde a “$query”.';
  }

  @override
  String get pvExercises => 'Exercícios';

  @override
  String get pvExercisesSub => 'Cada exercício e o histórico dele';

  @override
  String get pvRange4w => '4 semanas';

  @override
  String get pvRange3m => '3 meses';

  @override
  String get pvRange1y => '1 ano';

  @override
  String pvRangeWindow(String range) {
    return '$range em relação ao período anterior ($range)';
  }

  @override
  String pvLiftsSubRange(String window) {
    return '1RM estimado, melhor de $window';
  }

  @override
  String get pgWindow => 'Últimas 4 semanas em relação às 4 anteriores';

  @override
  String get pgLastFourWeeks => 'Últimas 4 semanas';

  @override
  String get pgMuscleTitle => 'Progresso muscular';

  @override
  String get pgMuscleEmpty =>
      'Treine os mesmos exercícios por algumas semanas para ver quais músculos progridem e quais estagnam.';

  @override
  String get pgMuscleGroupAttention => 'Precisam de atenção';

  @override
  String get pgMuscleGroupProgressing => 'Progredindo';

  @override
  String get pgMuscleGroupHolding => 'Mantendo';

  @override
  String get pgMuscleGroupNoData => 'Ainda sem dados suficientes';

  @override
  String get pgStatusProgressing => 'Progredindo';

  @override
  String get pgStatusHolding => 'Mantendo';

  @override
  String get pgStatusStagnating => 'Estagnado';

  @override
  String get pgStatusDeclining => 'Em queda';

  @override
  String get pgStatusNoData => 'Sem dados suficientes';

  @override
  String pgReasonLift(String exercise, String before, String after) {
    return '$exercise: $before → $after';
  }

  @override
  String pgReasonStagnating(String sets) {
    return 'Mesmos números com $sets séries por semana';
  }

  @override
  String pgReasonLessWork(String before, String after) {
    return 'Força mantida com menos séries ($before → $after por semana)';
  }

  @override
  String pgReasonMixed(String up, String down) {
    return '$up subiram, $down caíram';
  }

  @override
  String get pgReasonNotRecently => 'Não treinado nas últimas 4 semanas';

  @override
  String get pgReasonTooFew =>
      'Poucas sessões do mesmo exercício para comparar';

  @override
  String get pgReasonNoLoads => 'Nenhum peso registrado para comparar';

  @override
  String pgSetRir(String set, String rir) {
    return '$set @ $rir RIR';
  }

  @override
  String pgChange(String sign, String percent) {
    return '$sign$percent%';
  }

  @override
  String get pgMuscleSheetLifts =>
      'Melhor série de cada exercício, antes → recente';

  @override
  String pgMuscleSheetSets(String before, String after) {
    return 'Séries por semana: $before → $after';
  }

  @override
  String get pgMuscleSheetNote =>
      'Comparado pelo 1RM estimado, contando as reps em reserva quando registradas em todas as séries. Ficam de fora aquecimentos, semanas de deload e de introdução, e exercícios feitos em só um dos dois períodos.';

  @override
  String get pgVolumeTitle => 'Séries semanais por músculo';

  @override
  String get pgVolumeSub =>
      'Últimas 4 semanas · faixa: as 10–20 séries que muita gente busca';

  @override
  String get pgVolumeEmpty => 'Nenhuma série nas últimas 4 semanas ainda.';

  @override
  String get pgLiftsTitle => 'Exercícios principais';

  @override
  String get pgLiftsSub =>
      '1RM estimado, melhor das últimas 4 semanas em relação às 4 anteriores';

  @override
  String get pgLiftsEmpty =>
      'Faça os mesmos exercícios por algumas semanas para ver como evoluem.';

  @override
  String get pgKeptTitle => 'Força';

  @override
  String pgKeptYes(String change) {
    return 'Seus exercícios principais se mantiveram ($change)';
  }

  @override
  String pgKeptNo(String change) {
    return 'Seus exercícios principais caíram ($change)';
  }

  @override
  String get pgKeptEmpty =>
      'Registre os mesmos exercícios por algumas semanas para ver se sua força se mantém.';

  @override
  String get pgWeightTitle => 'Tendência do peso corporal';

  @override
  String pgWeightRate(String amount) {
    return '$amount por semana';
  }

  @override
  String pgWeightBasis(int count, int days) {
    return '$count pesagens em $days dias';
  }

  @override
  String pgWeightGoalWeeks(String goal, String left, int weeks) {
    return 'Meta $goal · faltam $left · cerca de $weeks semanas neste ritmo';
  }

  @override
  String pgWeightGoalAway(String goal, String left) {
    return 'Meta $goal · faltam $left · se afastando dela';
  }

  @override
  String get pgWeightGoalNone =>
      'Defina uma meta de peso para ver quanto falta.';

  @override
  String get pgWeightEmpty =>
      'Registre seu peso pelo menos 3 vezes em 10 dias para ver seu ritmo.';

  @override
  String get pgFatTitle => 'Gordura corporal';

  @override
  String pgFatValue(String percent) {
    return '$percent%';
  }

  @override
  String pgFatChange(String change, String day) {
    return '$change pontos desde $day';
  }

  @override
  String get pgFatOne => 'Uma medida até agora';

  @override
  String get pgLastThreeMonths => 'Últimos 3 meses';

  @override
  String pgWeightNoneRecent(String weight, String day) {
    return 'Nenhuma pesagem nas últimas 4 semanas. Última: $weight, $day.';
  }

  @override
  String get pgFatOneRecent => 'Uma leitura nos últimos 3 meses';

  @override
  String pgFatNoneRecent(String day) {
    return 'Última: $day; nenhuma nos últimos 3 meses';
  }

  @override
  String get pgFatEmpty =>
      'Adicione uma medida de gordura corporal, ou deixe o Apple Health trazê-la, para acompanhar aqui.';

  @override
  String get cardioLiveHeartRate => 'Frequência cardíaca';

  @override
  String get cardioLiveBpm => 'BPM';

  @override
  String get cardioLiveTimeInZone => 'Tempo na zona';

  @override
  String get cardioLiveAverage => 'Freq. cardíaca média';

  @override
  String get cardioLiveElapsed => 'Decorrido';

  @override
  String get cardioLiveFinish => 'Finalizar';

  @override
  String get cardioLiveOpen => 'Tela ao vivo';

  @override
  String get cardioLiveMore => 'Distância, ritmo e segmentos';

  @override
  String get cardioLiveNoHeart => 'Aguardando a frequência cardíaca';

  @override
  String cardioLiveSource(String source) {
    return 'Frequência cardíaca de $source';
  }

  @override
  String get cardioLiveZonesAssumed =>
      'Zonas de uma frequência cardíaca máxima estimada. Defina a sua nos Ajustes.';

  @override
  String get cardioLiveDistance => 'Distância';

  @override
  String get cardioLivePace => 'Ritmo';

  @override
  String get cardioLiveSegment => 'Segmento';

  @override
  String get cardioLiveTarget => 'Alvo';

  @override
  String get cardioLiveNotStarted => 'Comece a sessão para ver ao vivo.';

  @override
  String cardioLiveZoneRange(int low, int high) {
    return '$low–$high bpm';
  }

  @override
  String get wpTitle => 'Sua semana';

  @override
  String get wpOpen => 'Ver sua semana';

  @override
  String get wpWelcomeTitle => 'Um plano para a semana inteira';

  @override
  String get wpWelcomeBody =>
      'Musculação, cardio e dias de descanso distribuídos para as sessões fortes não baterem e cada músculo ter tempo de se recuperar.';

  @override
  String get wpWelcomeStrength =>
      'Musculação do seu programa, das suas rotinas ou de treinos Inteligentes';

  @override
  String get wpWelcomeCardio =>
      'Cardio que combina com seu objetivo, na maior parte zona 2 leve';

  @override
  String get wpWelcomeRest => 'Dias de descanso onde seu corpo precisa';

  @override
  String get wpWelcomeStart => 'Planejar minha semana';

  @override
  String get wpSetupTitle => 'Configure sua semana';

  @override
  String get wpSetupGoal => 'Para que você treina?';

  @override
  String get wpSetupDays => 'Dias de musculação por semana';

  @override
  String get wpSetupRest => 'Manter pelo menos um dia de descanso';

  @override
  String get wpSetupRestHint => 'Desative só se quiser treinar todos os dias.';

  @override
  String get wpSetupDone => 'Mostrar minha semana';

  @override
  String get wpProposalNote =>
      'Aqui está um plano para o resto desta semana. Confira e depois use. Você pode mudar qualquer dia mais tarde.';

  @override
  String get wpAccept => 'Usar este plano';

  @override
  String get wpRegenerate => 'Planejar o resto de novo';

  @override
  String get wpRegenerated => 'Resto da semana replanejado';

  @override
  String get wpSettings => 'Ajustes do planejador';

  @override
  String get wpRestDay => 'Dia de descanso';

  @override
  String wpSmartTitle(String focus) {
    return 'Treino inteligente · $focus';
  }

  @override
  String get wpSmartAny => 'Treino inteligente';

  @override
  String wpCardioTitle(String type, String modality) {
    return '$type · $modality';
  }

  @override
  String wpMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String wpZone(int zone) {
    return 'zona $zone';
  }

  @override
  String get wpStatusDone => 'Feito';

  @override
  String get wpStatusMissed => 'Perdido';

  @override
  String get wpTotalsTitle => 'Esta semana';

  @override
  String get wpTotalsSessions => 'Sessões';

  @override
  String get wpTotalsSets => 'Séries de força';

  @override
  String get wpTotalsCardio => 'Cardio';

  @override
  String get wpTotalsZones => 'Tempo nas zonas';

  @override
  String wpSetsDone(int sets) {
    return '$sets feitas';
  }

  @override
  String wpMinutesOf(int done, int planned) {
    return '$done de $planned min';
  }

  @override
  String wpZone2Planned(int minutes) {
    return '$minutes min de zona 2 planejados';
  }

  @override
  String wpZonesDone(int z1, int z2, int z3, int z4, int z5) {
    return 'Z1 $z1 · Z2 $z2 · Z3 $z3 · Z4 $z4 · Z5 $z5 min';
  }

  @override
  String get wpStart => 'Começar';

  @override
  String get wpMove => 'Mover para outro dia';

  @override
  String get wpSwap => 'Trocar com outro dia';

  @override
  String get wpRemove => 'Remover do plano';

  @override
  String get wpAddStrength => 'Adicionar musculação';

  @override
  String get wpAddCardio => 'Adicionar cardio leve';

  @override
  String get wpMoveTitle => 'Mover para';

  @override
  String get wpSwapTitle => 'Trocar com';

  @override
  String get wpRemoved => 'Removido do plano';

  @override
  String get wpNothing => 'Nada planejado';

  @override
  String wpDidThis(String what) {
    return 'Você treinou: $what';
  }

  @override
  String get wpDidLifting => 'musculação';

  @override
  String wpDidCardio(int minutes) {
    return '$minutes min de cardio';
  }

  @override
  String get wpTodayTitle => 'Plano de hoje';

  @override
  String get wpTodayRest =>
      'Hoje é dia de descanso. A recuperação faz parte do treino.';

  @override
  String get wpInviteTitle => 'Planeje a semana inteira';

  @override
  String get wpInviteBody =>
      'Força, cardio e descanso em uma só tela, para o seu objetivo.';

  @override
  String get wpEasyWeek => 'Semana leve do seu programa';

  @override
  String get wpReasonProgramSchedule => 'Seu programa treina neste dia.';

  @override
  String get wpReasonProgramNext =>
      'Próximo dia do seu programa, com intervalo desde o último.';

  @override
  String get wpReasonRoutinePlan =>
      'Seu plano da semana tem esta rotina neste dia.';

  @override
  String get wpReasonSplitRotation =>
      'Próximo dia da sua divisão, longe dos mesmos músculos.';

  @override
  String get wpReasonEasyWeek =>
      'Uma semana leve do seu programa: vá com calma.';

  @override
  String get wpReasonZone2Base =>
      'A zona 2 leve constrói a base que seu objetivo pede.';

  @override
  String get wpReasonZone2Support =>
      'Curto e leve: ajuda na recuperação sem atrapalhar a musculação.';

  @override
  String get wpReasonHardSession =>
      'Sua sessão forte, longe dos dias de pernas.';

  @override
  String get wpReasonLongSession =>
      'A sessão leve e longa da semana, em um dia sem musculação.';

  @override
  String get wpReasonRestAfterHard => 'Descanso após um dia forte.';

  @override
  String get wpReasonRestBeforeHard => 'Descanso para chegar bem amanhã.';

  @override
  String get wpReasonRestDay => 'Descanso: a recuperação faz parte do treino.';

  @override
  String get wpReasonAdded => 'Você adicionou isto.';

  @override
  String get tsTodayEyebrow => 'Hoje';

  @override
  String get tsDoneTitle => 'Feito por hoje';

  @override
  String get tsInProgressTitle => 'Treino em andamento';

  @override
  String get tsPartlyTitle => 'Parte de hoje está feita';

  @override
  String get tsPlannedTitle => 'Planejado para hoje';

  @override
  String get tsRestTitle => 'Hoje é dia de descanso';

  @override
  String get tsRestBody => 'A recuperação faz parte do treino.';

  @override
  String get tsNothingTitle => 'Nada planejado para hoje';

  @override
  String get tsNothingBody => 'Treine se tiver vontade ou vá com calma.';

  @override
  String get tsStillPlanned => 'Ainda planejado para hoje';

  @override
  String tsMinutes(String title, int minutes) {
    return '$title · $minutes min';
  }

  @override
  String get tsSummary => 'Resumo';

  @override
  String get tsContinue => 'Continuar';

  @override
  String get tsStart => 'Começar';

  @override
  String tsMissedYesterday(String what) {
    return 'Perdido ontem: $what';
  }

  @override
  String get tsUpNext => 'A seguir';

  @override
  String tsUpNextWhen(String when) {
    return 'A seguir · $when';
  }

  @override
  String tsTomorrow(String weekday) {
    return 'Amanhã · $weekday';
  }

  @override
  String tsInDays(String weekday, int days) {
    return '$weekday · em $days dias';
  }

  @override
  String get tsInSequence => 'O próximo do seu programa';

  @override
  String tsRestFirst(String when) {
    return '$when: dia de descanso';
  }

  @override
  String get tsNotToday => 'Não é para hoje. Você pode adiantar se quiser.';

  @override
  String get tsStartEarly => 'Adiantar';

  @override
  String get tsKindStrength => 'Força';

  @override
  String get tsKindCardio => 'Cardio';

  @override
  String get tsKindRest => 'Descanso';

  @override
  String tsSpot(String unit, int week, int day, String name) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Ciclo',
      'other': 'Semana',
    });
    return '$_temp0 $week · Dia $day · $name';
  }

  @override
  String tsSpotNoWeek(int day, String name) {
    return 'Dia $day · $name';
  }

  @override
  String tsSpotNoName(String unit, int week, int day) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Ciclo',
      'other': 'Semana',
    });
    return '$_temp0 $week · Dia $day';
  }

  @override
  String tsSpotDayOnly(int day) {
    return 'Dia $day';
  }

  @override
  String get tsWorkout => 'Treino';

  @override
  String get wpReasonYourPlan =>
      'Seu plano. O resto da semana é planejado em torno dele.';

  @override
  String get wpStatusSkipped => 'Pulado';

  @override
  String get paAdd => 'Planejar uma atividade';

  @override
  String get paEditTitle => 'Editar seu plano';

  @override
  String get paWhat => 'O quê';

  @override
  String get paWhen => 'Quando';

  @override
  String get paToday => 'Hoje';

  @override
  String get paTomorrow => 'Amanhã';

  @override
  String get paMore => 'Mais atividades';

  @override
  String get paMoreTitle => 'Mais atividades';

  @override
  String get paMoreCardio => 'Cardio';

  @override
  String get paMoreOther => 'Outros';

  @override
  String get paWhenTitle => 'Escolha um dia';

  @override
  String get paChange => 'Alterar';

  @override
  String paDayRelative(String relative, String day) {
    return '$relative · $day';
  }

  @override
  String get paDistance => 'Distância (km)';

  @override
  String get paDuration => 'Duração (min)';

  @override
  String paByItsBlocks(int minutes) {
    return '$minutes min, pelos blocos';
  }

  @override
  String get paRemoveBlocks => 'Remover os blocos';

  @override
  String get paHowHard => 'Intensidade';

  @override
  String get paEasy => 'Leve';

  @override
  String get paModerate => 'Moderado';

  @override
  String get paHard => 'Forte';

  @override
  String get paName => 'Nome (opcional)';

  @override
  String get paSave => 'Salvar';

  @override
  String get paRemove => 'Remover';

  @override
  String get paTypeRun => 'Corrida';

  @override
  String get paTypeRide => 'Pedal';

  @override
  String get paTypeSwim => 'Natação';

  @override
  String get paTypeHike => 'Trilha';

  @override
  String get paTypeSport => 'Esporte';

  @override
  String get paTypeStrength => 'Sessão de força';

  @override
  String get paTypeHardDay => 'Outro dia forte';

  @override
  String get paTypeRest => 'Dia de descanso';

  @override
  String paKm(String what, String km) {
    return '$what · $km km';
  }

  @override
  String paMin(String what, int minutes) {
    return '$what · $minutes min';
  }

  @override
  String get paDone => 'Feito';

  @override
  String get paSkip => 'Pular';

  @override
  String get paEdit => 'Editar';

  @override
  String get paNotYet => 'Ainda não';

  @override
  String paLine(String effort, int minutes) {
    return '$effort · $minutes min';
  }

  @override
  String wpForecast(String legs, String upper) {
    return 'Recuperação: pernas $legs · superiores $upper';
  }

  @override
  String get wpBandFresh => 'completa';

  @override
  String get wpBandRecovering => 'parcial';

  @override
  String get wpBandTired => 'baixa';

  @override
  String get ppTitle => 'Uma sugestão para o seu programa';

  @override
  String ppSwap(
    String day,
    String title,
    String otherDay,
    String otherTitle,
    String what,
  ) {
    return 'Trocar $title ($day) com $otherTitle ($otherDay): deixa livres as 48 horas antes de $what.';
  }

  @override
  String ppMove(String day, String title, String otherDay, String what) {
    return 'Mover $title ($day) para $otherDay: deixa livres as 48 horas antes de $what.';
  }

  @override
  String ppMilderLegs(String day, String title, String what, String when) {
    return '$title ($day) mais leve: uma série a menos em cada exercício de pernas, cada uma parando uma rep mais longe da falha. $what: $when.';
  }

  @override
  String ppMilderUpper(String day, String title, String what, String when) {
    return '$title ($day) mais leve: uma série a menos em cada exercício de costas e ombros, cada uma parando uma rep mais longe da falha. $what: $when.';
  }

  @override
  String ppTaper(
    String day,
    String title,
    int percent,
    String what,
    String when,
  ) {
    return '$title ($day) mais leve antes da sua prova: $percent% menos séries, mesmos pesos. $what: $when.';
  }

  @override
  String get ppWhenToday => 'hoje';

  @override
  String get ppWhenTomorrow => 'amanhã';

  @override
  String ppWhenOn(String weekday) {
    return '$weekday';
  }

  @override
  String ppWhenIn(int days) {
    return 'em $days dias';
  }

  @override
  String get ppAccept => 'Aceitar';

  @override
  String get ppDecline => 'Recusar';

  @override
  String get ppAccepted =>
      'Sugestão aplicada. Seu programa mantém a própria agenda.';

  @override
  String get noticeUndo => 'Desfazer';

  @override
  String get noticeDismiss => 'Dispensar';

  @override
  String smTaper(String what, String when) {
    return 'Menos séries antes da sua prova: $what, $when';
  }

  @override
  String get paMatters => 'É importante?';

  @override
  String get paImportanceRoutine => 'Habitual';

  @override
  String get paImportanceKey => 'Importante';

  @override
  String get paImportanceRace => 'Prova';

  @override
  String get paImportanceRoutineHint =>
      'Parte da sua semana: o plano só se ajusta um pouco em volta.';

  @override
  String get paImportanceKeyHint =>
      'As 48 horas anteriores ficam livres de trabalho pesado para o que ela exige.';

  @override
  String get paImportanceRaceHint =>
      'Como uma importante, e sua musculação fica mais leve nas duas semanas anteriores.';

  @override
  String paRepeat(String weekday) {
    return 'Toda semana: $weekday';
  }

  @override
  String paChangeSeries(String weekday) {
    return 'Alterar toda semana: $weekday';
  }

  @override
  String get paRemoveOnce => 'Remover só esta';

  @override
  String get paRemoveSeries => 'Remover esta e todas as seguintes';

  @override
  String get paHowOften => 'Com que frequência';

  @override
  String get paOnce => 'Só neste dia';

  @override
  String get paThisOne => 'Só esta';

  @override
  String get paLifting => 'Treino';

  @override
  String get paLiftingFree => 'Treino livre';

  @override
  String get paLiftingSmart => 'Treino inteligente';

  @override
  String get paLiftingTitle => 'Qual treino';

  @override
  String get paLiftingRoutines => 'Suas rotinas';

  @override
  String get wpPlanDay => 'Planejar este dia';

  @override
  String wpPlanOn(String day) {
    return 'Planejar: $day';
  }

  @override
  String wpDayOver(String weekday) {
    return 'Este dia já passou. Planeje o próximo ($weekday), uma vez ou toda semana.';
  }

  @override
  String get wpWeekThis => 'Esta semana';

  @override
  String get wpWeekNext => 'Próxima semana';

  @override
  String get wpWeekLast => 'Semana passada';

  @override
  String wpWeekRange(String from, String to) {
    return '$from – $to';
  }

  @override
  String get wpWeekPrevious => 'Semana anterior';

  @override
  String get wpWeekFollowing => 'Semana seguinte';

  @override
  String get wpBackToThisWeek => 'Voltar para esta semana';

  @override
  String get paWeekly => 'Semanal';

  @override
  String paImportanceLine(String importance, String rest) {
    return '$importance · $rest';
  }

  @override
  String get smAheadTitle => 'Vem aí';

  @override
  String get smAheadNone => 'Nada planejado para os próximos três dias.';

  @override
  String get smAheadUsed => 'O treino de hoje leva isto em conta.';

  @override
  String smReadinessHold(int score) {
    return 'Prontidão $score: mesmos pesos da última vez';
  }

  @override
  String smReadinessLighter(int score) {
    return 'Prontidão $score: menos séries, sem aumento de peso';
  }

  @override
  String smReadinessLighterCardio(int score) {
    return 'Prontidão $score: menos séries, sem aumento de peso, cardio leve';
  }

  @override
  String get smReadinessHoldPlain => 'Mesmos pesos da última vez';

  @override
  String get smReadinessLighterPlain => 'Menos séries, sem aumento de peso';

  @override
  String get smReadinessLighterCardioPlain =>
      'Menos séries, sem aumento de peso, cardio leve';

  @override
  String get smReadinessHoldWhy => 'Pesos mantidos, sua resposta de hoje';

  @override
  String get smReadinessLighterWhy => 'Mais leve hoje, sua resposta de hoje';

  @override
  String smWas(String value) {
    return '(era $value)';
  }

  @override
  String smNamesAnd(String first, String last) {
    return '$first e $last';
  }

  @override
  String smHeldNote(String names) {
    return 'Pesos: a progressão pedia mais em $names; hoje ficam os pesos da última vez.';
  }

  @override
  String smLighterLegs(String what, String when) {
    return 'Mais leve nas pernas: $what, $when';
  }

  @override
  String smLighterUpper(String what, String when) {
    return 'Mais leve nos superiores: $what, $when';
  }

  @override
  String smEasyCardio(String what, String when) {
    return 'O cardio continua leve: $what, $when';
  }

  @override
  String smHarder(String when) {
    return 'Um pouco mais hoje: dia de descanso $when';
  }

  @override
  String get smWhenTomorrow => 'amanhã';

  @override
  String smWhenOn(String weekday) {
    return '$weekday';
  }

  @override
  String get smPlanAsUsual => 'Planejar como sempre';

  @override
  String get smFollowPlans => 'Levar meus planos em conta';

  @override
  String get dtToday => 'Hoje';

  @override
  String dtNextLifting(String what, String when) {
    return 'Próximo: $what · $when';
  }

  @override
  String get dtTrainAgain => 'Treinar de novo hoje';

  @override
  String get dtAgainTitle => 'Segunda sessão de hoje';

  @override
  String get dtAgainBody =>
      'Os músculos que você já treinou hoje dão lugar aos outros, a menos que você os escolha.';

  @override
  String dtBackToNext(String when) {
    return 'Planejar para $when';
  }

  @override
  String dtSessionLine(String name, int minutes) {
    return '$name · $minutes min';
  }

  @override
  String get dtInProgressBody => 'Finalize antes de começar outro.';

  @override
  String dtDoneLine(String what) {
    return '$what hoje';
  }

  @override
  String dtDoneLineFrom(String what, String store) {
    return '$what hoje, de $store';
  }

  @override
  String dtNextCardio(String when) {
    return 'Próximo cardio · $when';
  }

  @override
  String get dtEasyOnly =>
      'Só opções leves: a sessão de hoje foi forte ou longa.';

  @override
  String get smWhenToday => 'hoje';

  @override
  String smNoCardioBlock(String what, String when) {
    return 'Sem bloco de cardio: $what, $when';
  }

  @override
  String get cardioWhyEasyAfterToday =>
      'Leve, após uma sessão forte ou longa mais cedo hoje.';

  @override
  String get cardioWhyEasyForReadiness =>
      'Leve, porque a Prontidão está baixa hoje.';

  @override
  String get daTodayInline => 'hoje';

  @override
  String daTomorrowInline(String weekday) {
    return 'amanhã · $weekday';
  }

  @override
  String get daWhyNoLifting => 'Para hoje: você ainda não fez musculação hoje.';

  @override
  String get daWhyNoCardio => 'Para hoje: nenhum cardio hoje ainda.';

  @override
  String get daWhyPlanned => 'Para hoje: está no plano de hoje.';

  @override
  String get daWhyWeekNeeds =>
      'Para hoje: senão o cardio desta semana não cabe nos dias que restam.';

  @override
  String daWhyLifted(String when, String what) {
    return 'Para $when: você já treinou $what hoje.';
  }

  @override
  String daWhyLiftedNoCardio(String when, String what) {
    return 'Para $when: você treinou $what hoje e não há cardio planejado para hoje.';
  }

  @override
  String daWhyCardioDone(String when, String what) {
    return 'Para $when: $what de hoje já cobre o cardio do dia.';
  }

  @override
  String daWhyCardioDoneFrom(String when, String what, String store) {
    return 'Para $when: $what de hoje, de $store, já cobre o cardio do dia.';
  }

  @override
  String daWhyCardioCounts(String when, String what) {
    return 'Para $when: $what de hoje já conta como o treino do dia.';
  }

  @override
  String daWhyCardioCountsFrom(String when, String what, String store) {
    return 'Para $when: $what de hoje, de $store, já conta como o treino do dia.';
  }

  @override
  String get daWhyInProgress =>
      'Há um treino em andamento. Finalize antes de começar outro.';

  @override
  String daBasis(String parts) {
    return 'Com base em $parts.';
  }

  @override
  String daJoin2(String a, String b) {
    return '$a e $b';
  }

  @override
  String daJoin3(String a, String b, String c) {
    return '$a, $b e $c';
  }

  @override
  String get daPartToday => 'o que você treinou hoje';

  @override
  String daPartTodayHealth(String store) {
    return 'o que você treinou hoje ($store incluído)';
  }

  @override
  String get daPartRecovery => 'sua recuperação';

  @override
  String get daPartWeekPlan => 'seu plano da semana';

  @override
  String get daPartCardioGoal => 'sua meta semanal de cardio';

  @override
  String get daChangeWeekPlan => 'Plano da semana';

  @override
  String get daChangeProfile => 'Perfil de treino';

  @override
  String get daChangeCardio => 'Ajustes de cardio';

  @override
  String get daAddCardio => 'Adicionar cardio hoje';

  @override
  String daSeeWorkout(String when) {
    return 'Ver o treino de $when';
  }

  @override
  String daSeeSession(String when) {
    return 'Ver a sessão de $when';
  }

  @override
  String get daHideNext => 'Ocultar';

  @override
  String get daCaptionToday => 'Para hoje';

  @override
  String get daCaptionDone => 'Feito hoje';

  @override
  String get daCaptionInProgress => 'Em andamento';

  @override
  String get anTitle => 'Análise do plano';

  @override
  String get anOpen => 'Ver a análise completa';

  @override
  String anCountOnTarget(int count) {
    return '$count no alvo';
  }

  @override
  String anCountWorthALook(int count) {
    return '$count para conferir';
  }

  @override
  String anCountHoldingBack(int count) {
    return '$count atrapalhando';
  }

  @override
  String get anAllOnTarget => 'Todos os pontos estão no alvo.';

  @override
  String anCheckedFor(String goal, String level) {
    return 'Analisado para $goal · $level';
  }

  @override
  String get anChangeProfile => 'Alterar objetivo';

  @override
  String get anEmpty => 'Adicione exercícios para ver como este plano se sai.';

  @override
  String get anSessionNote =>
      'Isto é uma única sessão. As análises semanais precisam de uma semana inteira: coloque a rotina no seu plano da semana ou em um programa para vê-las.';

  @override
  String get anStatusOnTarget => 'No alvo';

  @override
  String get anStatusWorthALook => 'Vale conferir';

  @override
  String get anStatusHoldingBack => 'Atrapalha você';

  @override
  String get anGuideline => 'Orientação';

  @override
  String get anGuidelineNote =>
      'Uma orientação, não uma nota: a pesquisa não define um padrão firme para isto.';

  @override
  String anInWeeks(String weeks) {
    return 'Nas semanas $weeks';
  }

  @override
  String anInWeek(String week) {
    return 'Na semana $week';
  }

  @override
  String get anInEveryWeek => 'Em todas as semanas';

  @override
  String anSets(num count, String value) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$value séries',
      one: '$value série',
    );
    return '$_temp0';
  }

  @override
  String anDays(num count, String value) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$value dias',
      one: '$value dia',
    );
    return '$_temp0';
  }

  @override
  String anMinutes(String minutes) {
    return '$minutes min';
  }

  @override
  String anNotClassified(String names) {
    return 'Ainda sem padrão de movimento: $names. Contam para os músculos, não para os padrões nem para o equilíbrio.';
  }

  @override
  String get anCheckKeyLift => 'Exercícios principais';

  @override
  String get anCheckMuscleVolume => 'Séries semanais';

  @override
  String get anCheckMuscleFrequency => 'Dias de treino por músculo';

  @override
  String get anCheckMovementPatterns => 'Padrões de movimento';

  @override
  String get anCheckPushPull => 'Empurrar e puxar';

  @override
  String get anCheckQuadHinge => 'Pernas: joelhos e quadril';

  @override
  String get anCheckRepRange => 'Faixas de reps';

  @override
  String get anCheckBackToBack => 'Dias seguidos';

  @override
  String get anCheckSessionMuscle => 'Séries por músculo por sessão';

  @override
  String get anCheckSessionWorkload => 'Tamanho da sessão';

  @override
  String get anCheckSessionTime => 'Tempo da sessão';

  @override
  String get anCheckProgression => 'Progressão';

  @override
  String get anCheckDeload => 'Semanas mais leves';

  @override
  String get anCheckEffort => 'Alvos de esforço';

  @override
  String get anSectionFindings => 'O que conferir';

  @override
  String get anSectionOnTarget => 'No alvo';

  @override
  String get anSectionWeeks => 'Semanas';

  @override
  String get anWeeksHint =>
      'Séries por semana em cada semana. Toque em uma para analisá-la.';

  @override
  String anWeekShort(String week) {
    return 'S$week';
  }

  @override
  String get anWeekLighter => 'Mais leve';

  @override
  String anShowingWeek(String week) {
    return 'Semana $week';
  }

  @override
  String get anSectionVolume => 'Séries semanais por músculo';

  @override
  String get anVolumeHint =>
      'Em destaque: a faixa para seu objetivo. Toque em um músculo para ver o que conta para ele.';

  @override
  String get anSectionGrid => 'Músculos por dia';

  @override
  String get anGridHint =>
      'Séries de cada músculo em cada dia. Contornado: pesado em dois dias seguidos.';

  @override
  String get anSectionFigure => 'Séries no corpo';

  @override
  String get anSectionBalance => 'Equilíbrio';

  @override
  String get anBalancePush => 'Empurrar';

  @override
  String get anBalancePull => 'Puxar';

  @override
  String get anBalanceKnee => 'Joelhos';

  @override
  String get anBalanceHip => 'Quadril';

  @override
  String anBalanceRange(String min, String max, String first, String second) {
    return 'Orientação: $second entre $min e $max vezes $first';
  }

  @override
  String get anSectionPatterns => 'Padrões de movimento';

  @override
  String get anPatternMissing => 'Nenhum';

  @override
  String get anSectionReps => 'Faixas de reps';

  @override
  String get anRepsHeavy => 'Pesado 1–5';

  @override
  String get anRepsModerate => 'Moderado 6–12';

  @override
  String get anRepsLight => 'Leve 13+';

  @override
  String get anSectionTime => 'Tempo da sessão';

  @override
  String anTimeBudget(String minutes) {
    return 'Suas sessões: $minutes min';
  }

  @override
  String get anTimeNoBudget =>
      'Salve seu perfil de treino para comparar as sessões com o tempo que você tem.';

  @override
  String anDrillTarget(String min, String max) {
    return 'Faixa para seu objetivo: $min–$max séries por semana';
  }

  @override
  String anDrillEmpty(String muscle) {
    return 'Nada neste plano treina $muscle.';
  }

  @override
  String get anDrillHelper => 'Músculos auxiliares contam parte de uma série.';

  @override
  String anDrillPerWeek(String sets) {
    return '$sets por semana';
  }

  @override
  String get anPatternSquat => 'Agachamento';

  @override
  String get anPatternHinge => 'Dobra de quadril';

  @override
  String get anPatternHorizontalPush => 'Empurrar na horizontal';

  @override
  String get anPatternVerticalPush => 'Empurrar acima da cabeça';

  @override
  String get anPatternHorizontalPull => 'Remada';

  @override
  String get anPatternVerticalPull => 'Puxada vertical';

  @override
  String get anLiftSquat => 'Agachamento';

  @override
  String get anLiftBench => 'Supino';

  @override
  String get anLiftDeadlift => 'Levantamento terra';

  @override
  String get anLiftOverhead => 'Desenvolvimento';

  @override
  String anVolumeTitle(String muscle, String sets) {
    return '$muscle: $sets por semana';
  }

  @override
  String anVolumeLow(String min, String max) {
    return 'Abaixo das $min–$max séries por semana que servem ao seu objetivo. O crescimento continua subindo com as séries semanais até mais ou menos aí.';
  }

  @override
  String get anVolumeMissing =>
      'Nada no plano treina este músculo diretamente.';

  @override
  String anVolumeHigh(String min, String max) {
    return 'Acima das $min–$max séries por semana que servem ao seu objetivo. Mais que isso raramente traz crescimento e custa recuperação.';
  }

  @override
  String anFrequencyTitle(String muscle, String days) {
    return '$muscle: $days por semana';
  }

  @override
  String anFrequencyBody(String days) {
    return 'Distribuídas em pelo menos $days por semana, as mesmas séries rendem mais.';
  }

  @override
  String anSessionMuscleTitle(String muscle, String sets, String day) {
    return '$muscle: $sets · $day';
  }

  @override
  String anSessionMuscleBody(String sets) {
    return 'Além de cerca de $sets para um músculo em uma sessão, mais séries acrescentam pouco.';
  }

  @override
  String anBackToBackTitle(String muscle, String day, String nextDay) {
    return '$muscle: $day e $nextDay';
  }

  @override
  String anBackToBackSameTitle(String muscle, String day) {
    return '$muscle: $day, dois dias seguidos';
  }

  @override
  String anBackToBackBody(String sets, String nextSets) {
    return '$sets e $nextSets em dias seguidos deixam pouco tempo para recuperar.';
  }

  @override
  String anPatternTitle(String pattern) {
    return 'Falta: $pattern';
  }

  @override
  String get anPatternBody =>
      'Um plano que cobre os movimentos básicos treina o corpo por igual.';

  @override
  String anPushPullTitle(String push, String pull) {
    return 'Empurrar $push · puxar $pull por semana';
  }

  @override
  String get anPushPullBody =>
      'Uma orientação comum é puxar mais ou menos tanto quanto empurrar.';

  @override
  String anQuadHingeTitle(String quad, String hinge) {
    return 'Joelhos $quad · quadril $hinge por semana';
  }

  @override
  String get anQuadHingeBody =>
      'Uma orientação comum mantém o trabalho de quadril (dobras de quadril, mesa flexora) perto do trabalho de joelhos (agachamentos, avanços, cadeira extensora).';

  @override
  String anRepsHeavyTitle(String share) {
    return '$share% das séries têm 1–5 reps';
  }

  @override
  String get anRepsHeavyBody =>
      'Para seu objetivo, a maioria das séries rende melhor com 6 reps ou mais. Séries muito pesadas custam mais recuperação para o mesmo crescimento.';

  @override
  String get anRepsNoHeavyTitle =>
      'Nenhuma série pesada nos exercícios principais';

  @override
  String anRepsFewHeavyTitle(String share) {
    return '$share% de séries pesadas nos exercícios principais';
  }

  @override
  String get anRepsStrengthBody =>
      'A força cresce mais com a prática de séries pesadas de 1–5 reps nos exercícios em que você quer ficar mais forte.';

  @override
  String anKeyLiftMissingTitle(String lift) {
    return 'Falta: $lift';
  }

  @override
  String get anKeyLiftMissingBody =>
      'Para ficar mais forte em um exercício, o plano precisa praticá-lo.';

  @override
  String anKeyLiftTitle(String lift, String sets, String days) {
    return '$lift: $sets em $days por semana';
  }

  @override
  String anKeyLiftBody(String sets, String days) {
    return 'A força sobe com cerca de $sets por semana do exercício, distribuídas em $days ou mais.';
  }

  @override
  String anWorkloadTitle(String day, String sets) {
    return '$day: $sets';
  }

  @override
  String anWorkloadBody(String sets) {
    return 'Além de cerca de $sets em uma sessão, o foco e o esforço caem nas últimas.';
  }

  @override
  String anTimeTitle(String day, String minutes) {
    return '$day: cerca de $minutes';
  }

  @override
  String anTimeBody(String minutes) {
    return 'Mais longa que os $minutes que você tem para uma sessão.';
  }

  @override
  String get anProgressionTitle => 'Todas as semanas são iguais';

  @override
  String get anProgressionBody =>
      'Nada muda de uma semana para outra e não há regra de progressão, então o plano nunca diz quando aumentar peso ou reps.';

  @override
  String anDeloadMissingTitle(String weeks) {
    return '$weeks semanas sem uma semana mais leve';
  }

  @override
  String get anDeloadMissingBody =>
      'Uma semana mais leve de vez em quando deixa o cansaço passar, para as semanas fortes continuarem rendendo.';

  @override
  String anDeloadHeavyTitle(String week) {
    return 'A semana $week quase não é mais leve';
  }

  @override
  String anDeloadHeavyBody(String share) {
    return 'Ela mantém $share% das séries de uma semana normal com o mesmo esforço.';
  }

  @override
  String get anEffortTitle => 'Sem alvos de esforço';

  @override
  String get anEffortBody =>
      'Nenhuma série diz com que esforço ir, então as semanas não dizem quando forçar e quando aliviar.';

  @override
  String get anOnTargetBody => 'Nada para mudar aqui.';

  @override
  String anFixAddSets(String sets, String muscle) {
    return 'Adicione cerca de $sets por semana. Músculo: $muscle.';
  }

  @override
  String anFixRemoveSets(String sets, String muscle) {
    return 'Tire cerca de $sets por semana. Músculo: $muscle.';
  }

  @override
  String anFixSpread(String muscle, String days) {
    return '$muscle: treine em $days por semana, movendo algumas séries para outro dia.';
  }

  @override
  String anFixMoveSets(String sets, String muscle, String day) {
    return '$muscle: mova cerca de $sets para outro dia. Dia atual: $day.';
  }

  @override
  String anFixSpaceDays(String day, String nextDay, String muscle) {
    return 'Coloque um dia de descanso entre $day e $nextDay, ou tire de um deles o trabalho deste músculo: $muscle.';
  }

  @override
  String anFixSpaceSameDay(String day, String muscle) {
    return 'Coloque um dia de descanso entre um dia $day e o próximo, ou tire de um deles o trabalho deste músculo: $muscle.';
  }

  @override
  String get anFixPatternSquat =>
      'Adicione um agachamento, leg press ou avanço.';

  @override
  String get anFixPatternHinge =>
      'Adicione um levantamento terra romeno, elevação pélvica ou extensão lombar.';

  @override
  String get anFixPatternHorizontalPush =>
      'Adicione um supino, flexão de braço ou supino na máquina.';

  @override
  String get anFixPatternVerticalPush => 'Adicione um desenvolvimento.';

  @override
  String get anFixPatternHorizontalPull => 'Adicione uma remada.';

  @override
  String get anFixPatternVerticalPull => 'Adicione uma barra fixa ou puxada.';

  @override
  String anFixMorePull(String sets) {
    return 'Adicione cerca de $sets de remadas ou puxadas por semana.';
  }

  @override
  String anFixMorePush(String sets) {
    return 'Adicione cerca de $sets de supinos, desenvolvimentos ou flexões por semana.';
  }

  @override
  String anFixMoreKnee(String sets) {
    return 'Adicione cerca de $sets de agachamentos, avanços ou cadeira extensora por semana.';
  }

  @override
  String anFixMoreHip(String sets) {
    return 'Adicione cerca de $sets de dobras de quadril ou mesa flexora por semana.';
  }

  @override
  String get anFixModerateReps => 'Passe algumas séries para 6–12 reps.';

  @override
  String get anFixHeavyReps =>
      'Faça algumas séries dos exercícios principais pesadas: 1–5 reps.';

  @override
  String get anFixLightReps =>
      'Adicione algumas séries mais leves de 13–20 reps.';

  @override
  String anFixTrimSets(String sets, String day) {
    return '$day: corte cerca de $sets ou divida em dois dias.';
  }

  @override
  String anFixTrimMinutes(String minutes, String day) {
    return '$day: corte cerca de $minutes, com menos séries ou descansos mais curtos.';
  }

  @override
  String get anFixLiftSquat =>
      'Adicione um agachamento ou uma variação próxima.';

  @override
  String get anFixLiftBench => 'Adicione um supino ou uma variação próxima.';

  @override
  String get anFixLiftDeadlift =>
      'Adicione um levantamento terra ou uma variação próxima.';

  @override
  String get anFixLiftOverhead =>
      'Adicione um desenvolvimento ou uma variação próxima.';

  @override
  String anFixLiftSets(String sets, String exercise) {
    return '$exercise: aumente até cerca de $sets por semana.';
  }

  @override
  String anFixLiftDays(String exercise, String days) {
    return '$exercise: treine em $days por semana.';
  }

  @override
  String get anFixProgression =>
      'Defina uma regra de progressão ou deixe as semanas finais um pouco mais difíceis.';

  @override
  String anFixDeload(String weeks) {
    return 'Planeje uma semana mais leve a cada $weeks semanas, mais ou menos.';
  }

  @override
  String anFixLightenDeload(String week) {
    return 'Na semana $week, corte cerca de um terço das séries ou pare mais longe da falha.';
  }

  @override
  String get anFixEffort =>
      'Defina as reps em reserva nas principais séries de trabalho.';

  @override
  String get anSectionSessionVolume => 'Séries por músculo';

  @override
  String get anSessionVolumeHint =>
      'Séries de cada músculo nesta sessão. Em destaque: até onde mais séries em uma sessão acrescentam pouco.';

  @override
  String get anWeeksLegend => 'Barras claras são semanas mais leves.';

  @override
  String anDrillTitle(String muscle, String sets) {
    return '$muscle: $sets por semana';
  }

  @override
  String get choiceStepperHint => 'Deslize para cima ou para baixo para mudar';

  @override
  String get choiceFilter => 'Filtrar';

  @override
  String choiceFilterLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Filtrar, $count ativos',
      one: 'Filtrar, $count ativo',
      zero: 'Filtrar',
    );
    return '$_temp0';
  }

  @override
  String get choiceShowing => 'Mostrando';

  @override
  String get choiceReset => 'Redefinir';

  @override
  String get choicePrevious => 'Anterior';

  @override
  String get choiceNext => 'Próximo';

  @override
  String get choiceRangeLightest => 'Mais leve';

  @override
  String get choiceRangeHeaviest => 'Mais pesado';

  @override
  String get choiceRangeStep => 'Passos de';

  @override
  String get choiceRangeAlsoHas => 'Também tem';

  @override
  String get choiceRangeAdd => 'Adicionar um peso';

  @override
  String choiceRangeRemove(String weight) {
    return 'Remover $weight';
  }

  @override
  String get gymWeightsRange => 'Faixa';

  @override
  String get gymWeightsPickEach => 'Um por um';

  @override
  String gymDumbbellPairs(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pares',
      one: '$count par',
    );
    return '$_temp0';
  }

  @override
  String gymKettlebellCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count kettlebells',
      one: '$count kettlebell',
    );
    return '$_temp0';
  }

  @override
  String get gymKettlebellHowMany => 'Quantos de cada';

  @override
  String gymWeightTimes(int count) {
    return '×$count';
  }

  @override
  String gymWeightCountOf(String weight) {
    return 'Quantos de $weight';
  }

  @override
  String get puAvailable => 'Atualização disponível';

  @override
  String puVersions(String from, String to) {
    return 'Versão $from → $to';
  }

  @override
  String puVersionTo(String to) {
    return 'Versão $to';
  }

  @override
  String puTitle(String program) {
    return 'Atualizar $program';
  }

  @override
  String get puStays =>
      'Treinos registrados, suas notas e os vídeos que você definiu ficam. Exercícios que você trocou ficam e recebem as novas séries.';

  @override
  String get puStaysEdited =>
      'Suas alterações neste plano ficam. Os treinos registrados, suas notas e os vídeos que você definiu também. Exercícios que você trocou ficam e recebem as novas séries.';

  @override
  String get puLosesEdits =>
      'Não dá para combinar sua cópia com a nova versão. Atualizar substitui suas alterações no plano. Treinos registrados, suas notas, os vídeos que você definiu e as trocas de exercícios que continuam no plano ficam.';

  @override
  String get puOwn => 'Fora da nova versão';

  @override
  String get puOwnHint => 'Os exercícios marcados ficam no seu plano.';

  @override
  String get puChanges => 'O que muda';

  @override
  String get puChangesHint => 'Desmarque um exercício para deixá-lo como está.';

  @override
  String get puNoChanges => 'Nenhum exercício, série ou nota muda.';

  @override
  String get puUpdate => 'Atualizar programa';

  @override
  String get puReplace => 'Substituir minha versão';

  @override
  String get puReplaceTitle => 'Substituir sua versão?';

  @override
  String puReplaceBody(String program) {
    return 'Suas alterações em $program serão perdidas. Não dá para desfazer.';
  }

  @override
  String get puKeep => 'Manter minha versão';

  @override
  String puUpdated(String program) {
    return 'Atualizado: $program';
  }

  @override
  String get puNotUpdated =>
      'O plano mudou nesse meio-tempo. Nada foi atualizado.';

  @override
  String get puEveryWeek => 'Todas as semanas';

  @override
  String puWeeks(int count, String weeks) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Semanas $weeks',
      one: 'Semana $weeks',
    );
    return '$_temp0';
  }

  @override
  String puFromTo(String what, String from, String to) {
    return '$what $from → $to';
  }

  @override
  String get puWeekCount => 'Semanas';

  @override
  String get puPercent => '% de 1RM';

  @override
  String get puReps => 'Reps';

  @override
  String get puWarmups => 'Aquecimentos';

  @override
  String get puRest => 'Descanso';

  @override
  String get puAdded => 'Adicionado';

  @override
  String get puRemoved => 'Removido';

  @override
  String puReplacedBy(String exercise) {
    return 'Trocado por $exercise';
  }

  @override
  String get puRestChanged => 'O descanso muda';

  @override
  String get puWarmupsChanged => 'As séries de aquecimento mudam';

  @override
  String get puTechniqueChanged => 'A técnica da última série muda';

  @override
  String get puSubstitutesChanged => 'As substituições mudam';

  @override
  String get puOtherChanged => 'A ordem, o superset ou o registro muda';

  @override
  String puNotes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'As notas de $count exercícios foram reescritas.',
      one: 'A nota de $count exercício foi reescrita.',
    );
    return '$_temp0';
  }

  @override
  String puVideos(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Os vídeos de $count exercícios mudam.',
      one: 'O vídeo de $count exercício muda.',
    );
    return '$_temp0';
  }

  @override
  String puRenamed(String from, String to) {
    return '$from agora se chama $to.';
  }

  @override
  String bpWeekPager(String unit, int week, int total) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Ciclo',
      'other': 'Semana',
    });
    return '$_temp0 $week de $total';
  }

  @override
  String get chartRange1M => '1M';

  @override
  String get chartRange3M => '3M';

  @override
  String get chartRange6M => '6M';

  @override
  String get chartRange1Y => '1A';

  @override
  String get chartRangeAll => 'Tudo';

  @override
  String get bodyChartRangeTooFew =>
      'Menos de duas pesagens neste período. Escolha um mais longo.';

  @override
  String get libFilterShow => 'Mostrar';

  @override
  String libFilterOnlyGym(String gym) {
    return 'Só o que há em $gym';
  }

  @override
  String libFilterGymHides(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Oculta $count exercícios',
      one: 'Oculta $count exercício',
      zero: 'Não oculta nada aqui',
    );
    return '$_temp0';
  }

  @override
  String thProgramSpot(String unit, String program, int week, int day) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Ciclo',
      'other': 'Semana',
    });
    return '$program · $_temp0 $week · Dia $day';
  }

  @override
  String thProgramDay(String program, int day) {
    return '$program · Dia $day';
  }

  @override
  String thWeekDay(String unit, int week, int day) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Ciclo',
      'other': 'Semana',
    });
    return '$_temp0 $week · Dia $day';
  }

  @override
  String get thPlannedEyebrow => 'Planejado para hoje';

  @override
  String thAboutMinutes(int minutes) {
    return 'cerca de $minutes min';
  }

  @override
  String thMoreExercises(int count) {
    return 'e mais $count';
  }

  @override
  String thAlsoToday(String what) {
    return 'Também hoje: $what';
  }

  @override
  String get thDoSomethingElse => 'Fazer outra coisa';

  @override
  String get thTrainAnyway => 'Treinar mesmo assim';

  @override
  String get thStart => 'Começar';

  @override
  String thInsteadOf(String name) {
    return 'No lugar de $name';
  }

  @override
  String get thInsteadOfRest => 'Treinar no seu dia de descanso';

  @override
  String thStaysPlanned(String name) {
    return '$name continua no plano, a menos que você pule.';
  }

  @override
  String get thOptSmart => 'Treino inteligente';

  @override
  String get thOptSmartBody => 'Feito para hoje com o que está descansado';

  @override
  String get thOptRoutine => 'Uma rotina';

  @override
  String get thOptRoutineNone => 'Crie uma ou comece de um modelo';

  @override
  String get thOptOtherDay => 'Outro dia desta semana';

  @override
  String get thOptCardio => 'Cardio';

  @override
  String get thOptCardioBody => 'Corrida, pedal, remo e mais';

  @override
  String get thOptEmpty => 'Treino vazio';

  @override
  String get thOptEmptyBody => 'Adicione exercícios no caminho';

  @override
  String get thOptSkip => 'Pular este dia';

  @override
  String thAndMore(String names, int count) {
    return '$names e mais $count';
  }

  @override
  String get thInProgress => 'Em andamento';

  @override
  String thExercisesOf(int done, int total) {
    return '$done de $total exercícios';
  }

  @override
  String thSetsOf(int done, int total) {
    return '$done de $total séries';
  }

  @override
  String get thNext => 'Próximo';

  @override
  String thElapsed(int minutes) {
    return '$minutes min';
  }

  @override
  String get thEndWorkout => 'Encerrar treino';

  @override
  String get thEndTitle => 'Encerrar este treino?';

  @override
  String get thEndBody =>
      'O que você registrou fica guardado. Você ainda pode editar pelo resumo.';

  @override
  String get thEndConfirm => 'Encerrar treino';

  @override
  String get dsDoneToday => 'Feito hoje';

  @override
  String dsTotal(String facts) {
    return 'Total: $facts';
  }

  @override
  String dsSessions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sessões',
      one: '$count sessão',
    );
    return '$_temp0';
  }

  @override
  String dsRecords(int count, String names) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count recordes',
      one: '$count recorde',
    );
    return '$_temp0: $names';
  }

  @override
  String thUpNext(String when) {
    return 'A seguir · $when';
  }

  @override
  String get thRestEyebrow => 'Dia de descanso';

  @override
  String get thRestTitle => 'Recupere-se e volte mais forte';

  @override
  String get thRestBody =>
      'A recuperação faz parte do treino. Sono e uma caminhada ajudam mais que uma sessão extra.';

  @override
  String get thPartLegs => 'Pernas';

  @override
  String get thPartPush => 'Peito, ombros, tríceps';

  @override
  String get thPartPull => 'Costas e bíceps';

  @override
  String get thReadyFresh => 'recuperação completa';

  @override
  String get thReadyAlmost => 'recuperação quase completa';

  @override
  String get thReadyToday => 'recuperação ainda hoje';

  @override
  String get thReadyTomorrow => 'recuperação até amanhã';

  @override
  String thReadyOn(String weekday) {
    return 'recuperação até $weekday';
  }

  @override
  String get thNothingEyebrow => 'Nada planejado para hoje';

  @override
  String get thNothingTitle => 'Treine se tiver vontade';

  @override
  String get thStartSmart => 'Começar treino inteligente';

  @override
  String thSmartAbout(String title, int minutes) {
    return '$title · cerca de $minutes min';
  }

  @override
  String get thRoutinesTitle => 'Ou uma das suas rotinas';

  @override
  String thAllRoutines(int count) {
    return 'Todas ($count)';
  }

  @override
  String get thStartEmpty => 'Começar um treino vazio';

  @override
  String get thWelcome => 'Olá';

  @override
  String get thFirstTitle => 'Vamos ao seu primeiro treino';

  @override
  String get thFirstBody =>
      'Escolha um programa pronto e a tela Hoje mostra o que treinar a cada dia.';

  @override
  String get thPickProgram => 'Escolher um programa';

  @override
  String thCycleWorkouts(int done, int planned) {
    String _temp0 = intl.Intl.pluralLogic(
      planned,
      locale: localeName,
      other: '$done de $planned treinos neste ciclo',
      one: '$done de $planned treino neste ciclo',
    );
    return '$_temp0';
  }

  @override
  String thLiftingDays(int done, int planned) {
    return '$done de $planned dias de musculação';
  }

  @override
  String thLiftingDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dias de musculação',
      one: '$count dia de musculação',
    );
    return '$_temp0';
  }

  @override
  String thCardioOf(int done, int target) {
    return '$done de $target min de cardio';
  }

  @override
  String thCardioMinutes(int minutes) {
    return '$minutes min de cardio';
  }

  @override
  String get thLegsRecovering => 'Pernas recuperando';

  @override
  String get thLegsFresh => 'Pernas descansadas';

  @override
  String get thUpperRecovering => 'Superiores recuperando';

  @override
  String get thUpperFresh => 'Superiores descansados';

  @override
  String thStripDay(String day, String state) {
    return '$day: $state';
  }

  @override
  String get thStripTrained => 'treinado';

  @override
  String get thStripLifting => 'musculação planejada';

  @override
  String get thStripCardio => 'cardio planejado';

  @override
  String get thStripFree => 'nada planejado';

  @override
  String get cardioYourWeek => 'Sua semana';

  @override
  String get cardioWeeklyTarget => 'Meta semanal';

  @override
  String get cardioTargetNone => 'Nenhuma';

  @override
  String get cardioNoCardioPlanned => 'Nenhum cardio planejado para você';

  @override
  String get cardioAfterLifting => 'Depois da musculação';

  @override
  String get cardioAfterLiftingHint =>
      'Um bloco curto e leve para fechar um dia de musculação';

  @override
  String get cardioStandalone => 'Sessões avulsas';

  @override
  String get cardioStandaloneHint => 'Nos dias sem musculação';

  @override
  String get cardioShapeLength => 'Duração';

  @override
  String get cardioShapeActivity => 'Atividade';

  @override
  String cardioSettingsRowSubtitle(int minutes, String shapes) {
    return '$minutes min por semana · $shapes';
  }

  @override
  String get cardioShapesBoth => 'depois da musculação + avulsas';

  @override
  String get cardioShapesAfter => 'depois da musculação';

  @override
  String get cardioShapesStandalone => 'avulsas';

  @override
  String get cardioSettingsRowNone => 'Nenhum cardio planejado';

  @override
  String get wpReasonAfterLifting =>
      'Um desaquecimento leve depois da musculação: o corpo já está quente, então sem aquecimento.';

  @override
  String get cardioWhyAfterLifting =>
      'Um bloco curto e leve depois da musculação de hoje: sem aquecimento, direto na zona 2.';

  @override
  String wpPlusCardio(int minutes) {
    return '+ $minutes min de cardio';
  }

  @override
  String get daWhyAfterLifting => 'Falta seu bloco leve depois da musculação.';

  @override
  String get gymWeightBands => 'Elásticos de resistência';

  @override
  String get gymBandsUnlisted => 'Não listados · qualquer cor';

  @override
  String gymBandsSummary(int count, String from, String to) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count elásticos',
      one: '$count elástico',
    );
    return '$_temp0 · $from a $to';
  }

  @override
  String get gymBandsHint =>
      'Os mais leves primeiro. Arraste para reordenar: esta é a escala do mais fácil ao mais difícil.';

  @override
  String get gymBandsEmpty =>
      'Nenhum elástico listado. As séries usam cores simples até você listar os seus.';

  @override
  String get gymBandsStartPower => 'Super bands';

  @override
  String get gymBandsStartMini => 'Mini bands';

  @override
  String get gymBandsStartFrom => 'Começar de um conjunto comum';

  @override
  String get gymBandAdd => 'Adicionar um elástico';

  @override
  String get gymBandsSort => 'Ordenar por resistência';

  @override
  String get gymBandsClear => 'Limpar a lista';

  @override
  String gymBandEdit(String band) {
    return 'Editar $band';
  }

  @override
  String get gymBandColour => 'Cor';

  @override
  String get gymBandName => 'Nome';

  @override
  String get gymBandNameHint => 'Opcional, ex.: Leve ou 41 mm';

  @override
  String gymBandResistance(String unit) {
    return 'Resistência ($unit)';
  }

  @override
  String get gymBandResistanceHint =>
      'Opcional. Os elásticos são vendidos por faixa; um só valor basta.';

  @override
  String get gymBandFrom => 'De';

  @override
  String get gymBandTo => 'Até';

  @override
  String get gymBandCount => 'Quantos';

  @override
  String get gymBandRemove => 'Remover elástico';

  @override
  String gymBandRange(String from, String to) {
    return '$from–$to';
  }

  @override
  String get choiceGymBands => 'Elásticos desta academia';

  @override
  String get choiceGymBandsAssist => 'Elásticos da academia, ajudando';

  @override
  String get choiceGymBandsResist => 'Elásticos da academia como carga';

  @override
  String get choiceGymBandsHelp =>
      'Cada série escolhe um dos elásticos da academia em que você treina, do mais leve ao mais pesado. Uma academia sem elásticos listados oferece cores simples.';

  @override
  String get bandRoleTitle => 'O elástico';

  @override
  String get bandRoleAssists => 'Ajuda';

  @override
  String get bandRoleResists => 'É a carga';

  @override
  String get bandRoleAssistsHelp =>
      'Um elástico mais leve é mais difícil; sem elástico é o mais difícil.';

  @override
  String get bandRoleResistsHelp =>
      'Um elástico mais pesado é mais difícil. Um elástico por série.';

  @override
  String get bandTarget => 'Elástico-alvo';

  @override
  String get bandTargetNone => 'Nenhum';

  @override
  String bandTargetSummary(String band) {
    return 'Elástico: $band';
  }

  @override
  String get choiceUseOwnList => 'Usar uma lista própria';

  @override
  String bandEstimatedLoad(String weight) {
    return '≈ $weight estimados';
  }

  @override
  String get cardioPhaseHaptics => 'Vibrar na troca de fase';

  @override
  String get cardioPhaseHapticsHint =>
      'Um padrão forte no celular e no Apple Watch quando uma sessão de cardio passa para a próxima fase.';

  @override
  String get cardioPhaseCues => 'Mostrar e tocar a troca de fase';

  @override
  String get cardioPhaseCuesHint =>
      'Uma contagem de 3 segundos e um aviso em tela cheia, com o som do timer de descanso.';

  @override
  String cardioPhaseOf(int phase, int phases) {
    return 'Fase $phase de $phases';
  }

  @override
  String cardioRoundOf(int round, int rounds) {
    return 'Rodada $round de $rounds';
  }

  @override
  String get cardioPhaseLeft => 'restantes';

  @override
  String cardioPhaseThen(String phase) {
    return 'Depois: $phase';
  }

  @override
  String get cardioPhaseLast => 'Última fase';

  @override
  String get cardioPhaseByHand => 'Toque em Próximo ao terminar';

  @override
  String get cardioPhaseRestart => 'Reiniciar fase';

  @override
  String get cardioPhaseRestarted => 'Fase reiniciada';

  @override
  String get cardioPhaseTimeline => 'Sessão';

  @override
  String cardioPhaseToGo(String time) {
    return 'faltam $time';
  }

  @override
  String get cardioPhaseNow => 'Agora';

  @override
  String cardioPhaseStartsIn(String phase) {
    return '$phase em';
  }

  @override
  String cardioPhaseStarted(String phase) {
    return 'Agora: $phase';
  }

  @override
  String get cardioLiveFullScreen => 'Tela cheia';

  @override
  String get cardioLiveFullScreenHint =>
      'Tempo, distância e frequência cardíaca são salvos na próxima série quando você finaliza.';

  @override
  String get devicesHeartFrom => 'Frequência cardíaca de';

  @override
  String devicesHeartUsing(String device) {
    return 'Usando $device';
  }

  @override
  String devicesHeartFallback(String primary, String device) {
    return '$primary não está enviando · usando $device';
  }

  @override
  String get devicesHeartNone => 'Nenhuma frequência cardíaca chegando';

  @override
  String get devicesHeartInUse => 'Frequência cardíaca em uso';

  @override
  String get tabWellness => 'Bem-estar';

  @override
  String get profileExercisesHint => 'Biblioteca, seus exercícios, vídeos';

  @override
  String get wlRowOff => 'Desativado';

  @override
  String get wlRowOn => 'Ativado';

  @override
  String wlRowOnWith(String store) {
    return 'Ativado · $store';
  }

  @override
  String get wlPageOn => 'Tudo em um só lugar';

  @override
  String get wlPageOff => 'Desativado';

  @override
  String get wlMasterOnHint =>
      'Prontidão, sono e dor muscular na tela Hoje, e a aba Bem-estar';

  @override
  String get wlMasterOffHint =>
      'Desativado: sem cartão na tela Hoje e sem a aba Bem-estar';

  @override
  String get wlGroupConnections => 'Conexões';

  @override
  String get wlGroupToday => 'Na tela Hoje';

  @override
  String get wlGroupTab => 'Na aba Bem-estar';

  @override
  String get wlGroupSleep => 'Sono';

  @override
  String get wlGroupData => 'Dados';

  @override
  String get wlSyncHint =>
      'Grava treinos e peso corporal; lê dados de sono e coração';

  @override
  String get wlSyncHintOff => 'Continua gravando seus treinos e peso corporal';

  @override
  String get wlAllowAction => 'Permitir';

  @override
  String get wlSoreness => 'Dor muscular';

  @override
  String get wlSorenessHint => 'Músculos ainda em recuperação';

  @override
  String get wlScores => 'Notas de Prontidão e Sono';

  @override
  String get wlScoresHint => 'Desativar oculta as duas, também na tela Hoje';

  @override
  String get wlTrainingLoad => 'Carga de treino';

  @override
  String get wlTrainingLoadHint =>
      'O mostrador de Desgaste e o cartão de carga';

  @override
  String get wlShownWithActivity =>
      'Aparece quando você tem atividade registrada ou importada';

  @override
  String get wlMuscleRecovery => 'Recuperação muscular';

  @override
  String get wlBiomarkers => 'Biomarcadores';

  @override
  String get wlBodyWeightOnly => 'Só peso corporal, sem relógio';

  @override
  String get wlNeedsWatch => 'Precisa de um relógio';

  @override
  String get wlSleepGoal => 'Meta de sono';

  @override
  String get wlSleepGoalBody =>
      'Quanto sono você busca em uma noite comum. O treino e o déficit de sono somam a isso.';

  @override
  String get wlSleepGoalSteps => 'Passos de 15 min · 6 h a 10 h';

  @override
  String wlHours(int hours) {
    return '$hours h';
  }

  @override
  String wlHoursMinutes(int hours, String minutes) {
    return '$hours h $minutes';
  }

  @override
  String wlDuration(int hours, String minutes) {
    return '$hours h $minutes min';
  }

  @override
  String wlMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String get wlDone => 'Pronto';

  @override
  String get wlReadiness => 'Prontidão';

  @override
  String get wlSleep => 'Sono';

  @override
  String get wlStrain => 'Desgaste';

  @override
  String get wlNoData => 'Sem dados';

  @override
  String get wlNeedsAccess => 'Precisa de acesso';

  @override
  String get wlLearning => 'Aprendendo';

  @override
  String get wlNotScored => 'Ainda sem nota';

  @override
  String wlAsleep(String time) {
    return 'Dormiu $time';
  }

  @override
  String wlLearningCount(int nights, int total) {
    return '$nights/$total';
  }

  @override
  String get wlNoSleepLastNight => 'Sem dados de sono da última noite';

  @override
  String get wlNoSleepThatNight => 'Sem dados de sono dessa noite';

  @override
  String wlLearningOf(int nights, int total) {
    return 'Aprendendo seu normal: $nights de $total noites';
  }

  @override
  String wlStrainPoints(int points) {
    String _temp0 = intl.Intl.pluralLogic(
      points,
      locale: localeName,
      other: '$points pontos de carga',
      one: '$points ponto de carga',
    );
    return '$_temp0';
  }

  @override
  String wlStrainSub(int points) {
    String _temp0 = intl.Intl.pluralLogic(
      points,
      locale: localeName,
      other: '$points pontos',
      one: '$points ponto',
    );
    return '$_temp0';
  }

  @override
  String get wlNothingYet => 'Nada hoje ainda';

  @override
  String get wlRestDay => 'Um dia de descanso';

  @override
  String get wlAddTitle => 'Adicione Sono e Prontidão';

  @override
  String get wlAddBody =>
      'Uma nota de Prontidão e uma de Sono toda manhã, e uma sessão mais leve oferecida em um dia baixo.';

  @override
  String wlConnect(String store) {
    return 'Conectar $store';
  }

  @override
  String get wlConnectNote =>
      'Só leitura. Vai para sua conta só se você ativar isso.';

  @override
  String get wlNewTitle => 'Novo: Sono e Prontidão';

  @override
  String wlNewBody(String store) {
    return 'Seus treinos já sincronizam com $store. Permita os dados de sono e coração e o Sore Today dá uma nota à sua noite e à sua manhã.';
  }

  @override
  String get wlStatusCalibrating => 'Calibrando';

  @override
  String get wlStatusBelow => 'Abaixo do normal';

  @override
  String get wlStatusSteady => 'Estável';

  @override
  String get wlStatusBuilding => 'Subindo';

  @override
  String get wlStatusPushing => 'Forçando';

  @override
  String get wlStatusOverreaching => 'Passando do ponto';

  @override
  String get wlLineCalibrating =>
      'Aprendendo sua semana habitual: leva 4 semanas e 8 dias de treino.';

  @override
  String get wlLineBelow => 'Menos que sua semana habitual.';

  @override
  String get wlLineSteady => 'Mantendo seu nível.';

  @override
  String get wlLineBuilding =>
      'Um pouco mais que o habitual: é daí que vem o progresso.';

  @override
  String get wlLinePushing =>
      'Uma semana grande; fique de olho no sono e na Prontidão.';

  @override
  String get wlLineOverreaching => 'Muito acima da sua semana habitual.';

  @override
  String wlLoadWeek(int points, String ratio) {
    String _temp0 = intl.Intl.pluralLogic(
      points,
      locale: localeName,
      other: '$points pontos em 7 dias · ×$ratio sua semana habitual',
      one: '$points ponto em 7 dias · ×$ratio sua semana habitual',
    );
    return '$_temp0';
  }

  @override
  String wlLoadWeekPlain(int points) {
    String _temp0 = intl.Intl.pluralLogic(
      points,
      locale: localeName,
      other: '$points pontos em 7 dias',
      one: '$points ponto em 7 dias',
    );
    return '$_temp0';
  }

  @override
  String wlUsualMark(int points) {
    return 'habitual $points';
  }

  @override
  String wlLiftingPoints(int points) {
    return 'Musculação $points';
  }

  @override
  String wlCardioPoints(int points) {
    return 'Cardio $points';
  }

  @override
  String wlLastNight(String from, String to) {
    return 'Última noite $from – $to';
  }

  @override
  String get wlHrv => 'HRV';

  @override
  String get wlNightHr => 'Freq. cardíaca noturna';

  @override
  String get wlBreathing => 'Respiração';

  @override
  String get wlSpo2 => 'SpO₂';

  @override
  String get wlTemperature => 'Temperatura';

  @override
  String get wlTimeAsleep => 'Tempo de sono';

  @override
  String get wlBodyWeight => 'Peso corporal';

  @override
  String get wlVo2max => 'VO₂ máx.';

  @override
  String get wlSteps => 'Passos';

  @override
  String get wlActiveEnergy => 'Energia ativa';

  @override
  String get wlTyped => 'digitado';

  @override
  String get wlStrainLoadTitle => 'Desgaste e carga';

  @override
  String wlScaleLine(int points, int reads) {
    return 'Seu dia de treino habitual tem $points pontos, então um dia assim marca $reads.';
  }

  @override
  String get wlScaleDefault =>
      'Até haver 6 dias de treino em 6 semanas, o Desgaste usa uma escala de 75: um dia de 75 pontos marca 63.';

  @override
  String get wlStrainInfo =>
      'Desgaste é o treino do dia em pontos de carga: 3 por série de trabalho, 1,5 por série leve, e cada minuto de cardio pela zona de frequência cardíaca. A escala segue seu próprio dia de treino habitual, então para a maioria das pessoas um dia assim marca cerca de 60.';

  @override
  String get wlLoadInfo =>
      'A carga de treino são os pontos de carga dos últimos 7 dias comparados à sua semana habitual, as últimas 6 semanas ÷ 6. Ela descreve a semana; não prevê nada.';

  @override
  String get wlSessions => 'Hoje';

  @override
  String wlHardSets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count séries pesadas × 3',
      one: '$count série pesada × 3',
    );
    return '$_temp0';
  }

  @override
  String wlEasySets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count séries leves × 1,5',
      one: '$count série leve × 1,5',
    );
    return '$_temp0';
  }

  @override
  String wlZoneMinutes(int minutes, int zone, String weight) {
    return '$minutes min na zona $zone × $weight';
  }

  @override
  String wlCardioMinutes(int minutes, String weight) {
    return '$minutes min × $weight';
  }

  @override
  String get wlLoadPoints => 'Pontos de carga';

  @override
  String wlTotalPoints(int points) {
    return '= $points';
  }

  @override
  String get wlNoTraining => 'Nenhum treino neste dia.';

  @override
  String wlLoadAgainst(int points, int usual) {
    String _temp0 = intl.Intl.pluralLogic(
      points,
      locale: localeName,
      other:
          '$points pontos nos últimos 7 dias contra uma semana habitual de $usual.',
      one:
          '$points ponto nos últimos 7 dias contra uma semana habitual de $usual.',
    );
    return '$_temp0';
  }

  @override
  String get wlSixWeeks => '6 semanas';

  @override
  String get wlBlocks => 'Blocos de 7 dias';

  @override
  String get wlUsualWeek => 'Semana habitual';

  @override
  String get wlLifting => 'Musculação';

  @override
  String get wlCardio => 'Cardio';

  @override
  String get wlSetsPerMuscle => 'Séries por músculo';

  @override
  String get wlInProgress => 'em Progresso';

  @override
  String get wlWorkout => 'Treino';

  @override
  String get wlSorenessOverline => 'DOR MUSCULAR';

  @override
  String wlRecovering(String muscles) {
    return 'Recuperando: $muscles';
  }

  @override
  String wlFromWorkouts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Dos seus últimos $count treinos',
      one: 'Do seu último treino',
    );
    return '$_temp0';
  }

  @override
  String get wlExportNote =>
      'O arquivo contém seus dados de saúde: sono, coração, check-ins e Prontidão.';

  @override
  String get wlInfo => 'O que é isto?';

  @override
  String get ciOverline => 'CHECK-IN';

  @override
  String get ciPastOverline => 'SEM CHECK-IN NESTE DIA';

  @override
  String get ciThreeQuestions => 'Três perguntas';

  @override
  String get ciQuestion => 'Como você se sente nesta manhã?';

  @override
  String ciPastQuestion(String weekday) {
    return 'Como você se sentiu de manhã? ($weekday)';
  }

  @override
  String get ciBody => 'Quanta dor muscular, descanso e estresse você sente.';

  @override
  String get ciBodyNight =>
      'Quanta dor muscular, descanso e estresse você sente, e quando dormiu.';

  @override
  String get ciCheckIn => 'Fazer check-in';

  @override
  String get ciNotToday => 'Hoje não';

  @override
  String get ciAdd => 'Adicionar check-in';

  @override
  String get ciLeaveEmpty => 'Deixar vazio';

  @override
  String get ciSheetTitle => 'Check-in da manhã';

  @override
  String get ciTodayTitle => 'Check-in de hoje';

  @override
  String ciAnsweredAt(String time) {
    return 'respondido às $time';
  }

  @override
  String get ciChangeAnyTime => 'Mude quando quiser hoje.';

  @override
  String get ciLastNight => 'Última noite';

  @override
  String get ciClear => 'Limpar';

  @override
  String get ciBedtime => 'Hora de dormir';

  @override
  String get ciWakeTime => 'Hora de acordar';

  @override
  String get ciSetTime => 'Definir';

  @override
  String get ciNightHint =>
      'Sem noite do relógio: adicione quando você dormiu ou deixe assim.';

  @override
  String ciInBed(String time) {
    return '$time na cama';
  }

  @override
  String get ciSleepQuality => 'Qualidade do sono';

  @override
  String get ciQualityLow => '1 ruim';

  @override
  String get ciQualityHigh => '5 ótima';

  @override
  String get ciSoreness => 'Dor muscular';

  @override
  String get ciSorenessLow => '1 nenhuma';

  @override
  String get ciSorenessHigh => '5 muita dor';

  @override
  String get ciRested => 'Descanso';

  @override
  String get ciRestedQuestion => 'Como está seu descanso?';

  @override
  String get ciRestedLow => '1 sem energia';

  @override
  String get ciRestedHigh => '5 com energia';

  @override
  String get ciStress => 'Estresse';

  @override
  String get ciStressLow => '1 calma';

  @override
  String get ciStressHigh => '5 muito estresse';

  @override
  String get ciHeart => 'Frequência cardíaca de repouso ou HRV';

  @override
  String get ciOptional => 'opcional';

  @override
  String get ciRestingHr => 'Frequência cardíaca de repouso';

  @override
  String get ciBpm => 'bpm';

  @override
  String get ciHrv => 'HRV';

  @override
  String get ciMs => 'ms';

  @override
  String ciRange(int low, int high) {
    return '$low a $high';
  }

  @override
  String get ciSave => 'Salvar';

  @override
  String get ciConfirmTitle => 'Está certo?';

  @override
  String ciConfirmShort(String from, String to, String length) {
    return 'De $from a $to são $length de sono. Menos de uma hora é raro: confira a hora de acordar.';
  }

  @override
  String ciConfirmLong(String from, String to, String length) {
    return 'De $from a $to são $length de sono. Mais de 14 horas é raro: confira a hora de dormir.';
  }

  @override
  String get ciChange => 'Alterar';

  @override
  String get ciConfirmSave => 'Sim, salvar';

  @override
  String get ciAnswersTitle => 'Check-in desta manhã';

  @override
  String get ciPastAnswersTitle => 'Check-in daquela manhã';

  @override
  String ciOfFive(int value) {
    return '$value de 5';
  }

  @override
  String get ciOfFiveSuffix => ' de 5';

  @override
  String ciNightLine(String from, String to, String length) {
    return 'Noite registrada $from – $to, $length na cama';
  }

  @override
  String ciQualityLine(String answer) {
    return 'qualidade $answer';
  }

  @override
  String ciTypedHr(int bpm) {
    return 'Frequência cardíaca de repouso $bpm bpm';
  }

  @override
  String ciTypedHrv(int ms) {
    return 'HRV $ms ms';
  }

  @override
  String ciYouSaid(String answer) {
    return 'Você respondeu $answer nesta manhã';
  }

  @override
  String get wlDailyCheckIn => 'Check-in diário';

  @override
  String get wlDailyCheckInHint =>
      'Dor, descanso, estresse: três toques toda manhã';

  @override
  String get wlCheckInShown => 'Check-in';

  @override
  String get wlCheckInShownHint => 'As respostas desta manhã';

  @override
  String wlSetUpBody(String store) {
    return 'Ative passo a passo: o que você ganha, a conexão com $store, o check-in da manhã.';
  }

  @override
  String get wlSetUp => 'Configurar Bem-estar';

  @override
  String get wlSetUpNote => 'Os dados já coletados ficam até você excluí-los.';

  @override
  String wlDaysCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dias',
      one: '$count dia',
    );
    return '$_temp0';
  }

  @override
  String wlCheckInsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count check-ins',
      one: '$count check-in',
    );
    return '$_temp0';
  }

  @override
  String wlStoredBoth(String days, String checkIns) {
    return '$days e $checkIns guardados';
  }

  @override
  String wlStoredOne(String what) {
    return 'Guardado: $what';
  }

  @override
  String get wgWhatTitle => 'Treine conforme sua recuperação';

  @override
  String get wgWhatBody =>
      'O Sore Today lê sua noite e seus treinos e diz toda manhã com que intensidade ir.';

  @override
  String get wgWhatToday => 'Prontidão e dor muscular na tela Hoje';

  @override
  String get wgWhatTodayHint => 'Toda manhã, antes de você treinar';

  @override
  String get wgWhatLighter =>
      'Em um dia mais baixo, a tela Hoje oferece pesos mantidos, uma sessão mais leve ou um cardio mais fácil';

  @override
  String get wgWhatLighterHint => 'Você escolhe, e vale só naquele dia';

  @override
  String get wgWhatTab => 'A aba Bem-estar';

  @override
  String get wgWhatTabHint => 'Sono, desgaste, energia e suas tendências';

  @override
  String get wgTurnOn => 'Ativar Bem-estar';

  @override
  String get wgNotNow => 'Agora não';

  @override
  String get wgConnectBody =>
      'Seu relógio ou anel já registra como você dorme. O Sore Today lê isso para dar uma nota à sua noite e à sua manhã.';

  @override
  String get wgReadSleep => 'Sono';

  @override
  String get wgReadSleepHint => 'Fases, tempo de sono, hora de dormir';

  @override
  String get wgReadHeart =>
      'Variabilidade da frequência cardíaca e frequência cardíaca noturna';

  @override
  String get wgReadHeartHint => 'Comparadas ao seu próprio normal';

  @override
  String get wgReadBody => 'Respiração, SpO₂ e temperatura';

  @override
  String get wgReadBodyHint => 'Só para avisar, nunca para somar';

  @override
  String get wgWrites => 'Grava seus treinos e peso corporal';

  @override
  String get wgWritesHint => 'Como a sincronização já faz hoje';

  @override
  String wgConnectNote(String store) {
    return 'Só leitura. Fica neste celular, a menos que você deixe sua conta sincronizar. O próximo a perguntar é $store.';
  }

  @override
  String get wgCheckInTitle => 'Faça um check-in toda manhã';

  @override
  String get wgCheckInBody =>
      'Quanta dor, quanto descanso, quanto estresse: três perguntas rápidas. Isso seu relógio não sente.';

  @override
  String get wgCheckInNote =>
      'Sem relógio? O check-in também pergunta quando você dormiu.';

  @override
  String get wgTurnOnCheckIn => 'Ativar';

  @override
  String get wgDoneTitle => 'Bem-estar está ativado';

  @override
  String get wgDoneBody =>
      'O Desgaste e a carga de treino começam agora a partir do seu registro; suas noites e check-ins são guardados a partir de hoje.';

  @override
  String get wgConnected => 'Conectado';

  @override
  String get wgNotConnected => 'Não conectado';

  @override
  String get wgMorningCheckIn => 'Check-in da manhã';

  @override
  String get wgSorenessOnToday => 'Dor muscular na tela Hoje';

  @override
  String get wgTabAdded => 'Adicionada à barra de abas';

  @override
  String get wgWhere => 'Mude qualquer coisa em Perfil → Bem-estar.';

  @override
  String get wgNewOverline => 'NOVO';

  @override
  String get wgNewTitle => 'Novo: Bem-estar';

  @override
  String get wgNewBody =>
      'Seus músculos doloridos aqui toda manhã, um check-in diário e a aba Bem-estar com desgaste e carga de treino.';

  @override
  String get wgSetItUp => 'Configurar';

  @override
  String get wgNewNote => 'Cerca de um minuto. Depois: Perfil → Bem-estar.';

  @override
  String get slGreat => 'Ótimo';

  @override
  String get slGood => 'Bom';

  @override
  String get slFair => 'Regular';

  @override
  String get slPoor => 'Ruim';

  @override
  String get slTimeAsleep => 'Tempo de sono';

  @override
  String get slEfficiency => 'Eficiência';

  @override
  String get slContinuity => 'Continuidade';

  @override
  String get slDeepSleep => 'Sono profundo';

  @override
  String get slRemSleep => 'Sono REM';

  @override
  String get slDip => 'Queda da frequência cardíaca';

  @override
  String get slBedtimeConsistency => 'Regularidade da hora de dormir';

  @override
  String slWeight(String weight) {
    return '× $weight%';
  }

  @override
  String get slDeep => 'Profundo';

  @override
  String get slRem => 'REM';

  @override
  String get slLight => 'Leve';

  @override
  String get slAwake => 'Acordado';

  @override
  String get slLoggedByYou => 'Registrada por você';

  @override
  String slAsleepNeeded(String needed) {
    return 'de sono · necessário: $needed';
  }

  @override
  String slInBedNeeded(String needed) {
    return 'na cama · necessário: $needed';
  }

  @override
  String slTonight(String time) {
    return 'Hoje à noite: $time';
  }

  @override
  String slDebt(String time) {
    return 'Déficit $time';
  }

  @override
  String slOfNeeded(String asleep, String needed) {
    return '$asleep de $needed necessárias';
  }

  @override
  String slInBedOfNeeded(String inBed, String needed) {
    return '$inBed na cama de $needed necessárias';
  }

  @override
  String slEfficiencyValue(int percent) {
    return '$percent% do seu tempo na cama';
  }

  @override
  String slAwakenings(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count despertares',
      one: '$count despertar',
      zero: 'Nenhum despertar',
    );
    return '$_temp0';
  }

  @override
  String slOf(String value, String target) {
    return '$value de $target';
  }

  @override
  String slDipValue(int percent, int day, int night) {
    return '$percent%: $day bpm de dia, $night à noite';
  }

  @override
  String slAsleepAt(String time) {
    return 'Dormiu às $time';
  }

  @override
  String slInBedAt(String time) {
    return 'Na cama às $time';
  }

  @override
  String slNoUsualBedtime(String at) {
    return '$at. Uma hora de dormir habitual precisa de 3 noites em uma semana';
  }

  @override
  String slAtUsual(String at, String usual) {
    return '$at, sua hora habitual $usual';
  }

  @override
  String slAfterUsual(String at, int minutes, String usual) {
    return '$at, $minutes min depois da sua hora habitual $usual';
  }

  @override
  String slBeforeUsual(String at, int minutes, String usual) {
    return '$at, $minutes min antes da sua hora habitual $usual';
  }

  @override
  String get slMissingStages =>
      'Nenhuma fase foi registrada nesta noite, então sono profundo e REM ficam de fora.';

  @override
  String get slMissingDip =>
      'Sem a sua frequência cardíaca do dia anterior, a queda da frequência cardíaca fica de fora.';

  @override
  String get slMissingBedtime =>
      'A regularidade da hora de dormir começa quando houver 3 das últimas 7 noites.';

  @override
  String get slMissingRest => 'As outras partes contam mais.';

  @override
  String get slQuality => 'Qualidade';

  @override
  String slYouSaid(int quality) {
    return 'Você respondeu $quality de 5';
  }

  @override
  String get slBedtime => 'Hora de dormir';

  @override
  String get slToday => 'Hoje';

  @override
  String slBankShort(String time) {
    return '$time a menos nas últimas 7 noites';
  }

  @override
  String slBankAhead(String time) {
    return '$time a mais nas últimas 7 noites';
  }

  @override
  String get slBankEven => 'Em equilíbrio nas últimas 7 noites';

  @override
  String get slBankCaption =>
      'Minutos em relação à sua meta, os mais recentes à direita. As noites recentes contam mais; um déficit é pago ao longo de várias noites.';

  @override
  String slPlus(String time) {
    return '+ $time';
  }

  @override
  String get slYourGoal => 'Sua meta';

  @override
  String get slForTraining => 'Pelo treino do dia';

  @override
  String slPoints(int points) {
    String _temp0 = intl.Intl.pluralLogic(
      points,
      locale: localeName,
      other: '$points pontos',
      one: '$points ponto',
    );
    return '$_temp0';
  }

  @override
  String get slPayingBack => 'Pagando o déficit';

  @override
  String slQuarterOf(String time) {
    return 'um quarto de $time';
  }

  @override
  String get slChangeGoal => 'Alterar meta de sono';

  @override
  String get slLast14 => 'Últimas 14 noites';

  @override
  String slGoal(String goal) {
    return 'meta $goal';
  }

  @override
  String get slBank => 'Banco de sono';

  @override
  String get slNeededTonight => 'Sono necessário hoje à noite';

  @override
  String get slNeededAfter => 'Sono necessário na noite seguinte';

  @override
  String get slStages => 'Fases';

  @override
  String get slContributors => 'O que contribui';

  @override
  String get slLastNight => 'Última noite';

  @override
  String get slInfo =>
      'O Sono dá uma nota até 100 ao seu sono principal, comparado ao sono de que você precisava: tempo de sono, eficiência, despertares, sono profundo e REM, quanto sua frequência cardíaca caiu e quão perto da sua hora habitual você foi dormir. Uma noite registrada no check-in recebe a nota pela duração, pela sua resposta de qualidade e pela hora de dormir.';

  @override
  String get slAsleep => 'de sono';

  @override
  String get slInBed => 'na cama';

  @override
  String slQualityOf(int quality) {
    return '$quality de 5';
  }

  @override
  String get slQualityLabel => 'qualidade';

  @override
  String get slChangeNight => 'Alterar hora de dormir ou de acordar';

  @override
  String get slLoggedNote =>
      'Sem relógio ou anel não há fases, eficiência nem queda da frequência cardíaca. Uma noite gravada pelo relógio sempre substitui a que você registrou.';

  @override
  String get slLoggedCaption =>
      'Uma noite registrada conta como uma medida para o sono necessário e o banco de sono.';

  @override
  String get slNeedsWatchOrCheckIn => 'Precisa de um relógio ou do check-in';

  @override
  String get rdOverline => 'PRONTIDÃO';

  @override
  String get rdHigh => 'Alta';

  @override
  String get rdModerate => 'Moderada';

  @override
  String get rdLow => 'Baixa';

  @override
  String get rdFromWatch => 'Do seu relógio';

  @override
  String get rdFromCheckIn => 'Do seu check-in';

  @override
  String get rdFromBoth => 'Do seu relógio e do seu check-in';

  @override
  String get rdLearningNormal => 'Aprendendo seu normal';

  @override
  String rdChipHrv(int value) {
    return 'HRV $value';
  }

  @override
  String rdChipNightHr(int value) {
    return 'FC noturna $value';
  }

  @override
  String rdChipSleep(int score) {
    return 'Sono $score';
  }

  @override
  String get rdAddFeel => 'Diga como você se sente';

  @override
  String get rdAddFeelBody => 'Três toques; a Prontidão leva em conta.';

  @override
  String get rdLineBodySignals =>
      'Vários sinais estão fora da sua faixa normal. Um dia leve pode ajudar.';

  @override
  String rdLineLowHard(String name) {
    return 'A Prontidão está baixa e $name é uma sessão forte.';
  }

  @override
  String get rdLineLow =>
      'A Prontidão está baixa hoje. Um dia leve pode cair bem.';

  @override
  String get rdLineOverreaching =>
      'Uma semana de treino muito grande: bem acima do seu habitual.';

  @override
  String rdLineSleepDebt(String time) {
    return 'Faltam $time de sono nesta semana.';
  }

  @override
  String get rdLineBouncedBack =>
      'De volta a Alta depois de dois dias mais baixos.';

  @override
  String get rdLineModerateHold =>
      'A Prontidão está um pouco baixa. Manter seus pesos hoje pode ser uma boa.';

  @override
  String rdLineModerate(String name) {
    return 'A Prontidão está moderada. $name como planejado.';
  }

  @override
  String get rdLineModerateCardio =>
      'A Prontidão está moderada. Seu cardio como planejado.';

  @override
  String get rdLineModerateFree => 'A Prontidão está moderada. Um dia normal.';

  @override
  String rdLineHigh(String name) {
    return 'A Prontidão está alta. Um bom dia para $name.';
  }

  @override
  String get rdLineHighFree => 'A Prontidão está alta. Aproveite o dia.';

  @override
  String get rdLighterTitle => 'Mais leve hoje?';

  @override
  String get rdRestTitle => 'Mais fácil hoje?';

  @override
  String get rdLighterBody =>
      'Uma série a menos em cada exercício com três ou mais, uma rep a mais em reserva onde o plano define RIR, sem aumento de peso, e cardio mais fácil. Só hoje.';

  @override
  String get rdRestBody =>
      'Descanse hoje ou mantenha a sessão e deixe-a mais leve. Seu plano fica como está.';

  @override
  String get rdGoLighter => 'Ir mais leve';

  @override
  String get rdMoveIt => 'Mover';

  @override
  String get rdAsPlanned => 'Treinar como planejado';

  @override
  String get rdRestToday => 'Descansar hoje';

  @override
  String rdChoseLighter(String name) {
    return '$name: mais leve hoje.';
  }

  @override
  String get rdChoseMoved => 'Movido para amanhã.';

  @override
  String get rdChoseRestOnly => 'Descansando hoje.';

  @override
  String rdChoseRest(String name) {
    return 'Descansando hoje. $name continua no seu plano.';
  }

  @override
  String rdLighterNotice(String name) {
    return '$name: mais leve hoje';
  }

  @override
  String rdMovedNotice(String name) {
    return 'Movido para amanhã: $name';
  }

  @override
  String get rdRestNotice => 'Dia de descanso anotado';

  @override
  String get rdCantMove => 'Não dá para mover este dia para amanhã';

  @override
  String get rdHoldTitle => 'Manter seus pesos hoje?';

  @override
  String get rdHoldBody =>
      'Mesmos pesos da última vez em todos os exercícios. Séries, reps e cardio como planejado. Só hoje.';

  @override
  String get rdKeepWeights => 'Manter pesos';

  @override
  String get rdCardioTitle => 'Cardio mais fácil hoje?';

  @override
  String rdCardioBody(String name) {
    return '$name em ritmo leve (zona 2) e cerca de um quarto mais curto. Só hoje.';
  }

  @override
  String get rdMakeEasier => 'Deixar mais fácil';

  @override
  String get rdAsPlannedShort => 'Como planejado';

  @override
  String get rdNoteLearning => 'Seu normal ainda está sendo aprendido.';

  @override
  String get rdNoteCheckIn => 'Do seu check-in.';

  @override
  String rdHeldNotice(String name) {
    return '$name: pesos mantidos hoje';
  }

  @override
  String get rdCardioNotice => 'Cardio mais fácil hoje';

  @override
  String rdChoseHold(String name) {
    return '$name: mesmos pesos da última vez, só hoje.';
  }

  @override
  String rdChoseCardio(String name) {
    return '$name: mais fácil hoje.';
  }

  @override
  String get rdHeldChip => 'Pesos mantidos';

  @override
  String get rdEasierChip => 'Mais fácil hoje';

  @override
  String get wlGroupTraining => 'Treino';

  @override
  String get rdApplies => 'Aplicar mudanças';

  @override
  String get rdAppliesAsk => 'Perguntar todo dia';

  @override
  String get rdAppliesAuto => 'Sozinho';

  @override
  String get rdAppliesAutoHint => 'Quando seu normal for conhecido';

  @override
  String get rdAppliesSheetBody =>
      'Quando a Prontidão sugere pesos mantidos ou uma sessão mais leve.';

  @override
  String get rdAppliesAskBody =>
      'A tela Hoje pergunta uma vez; você escolhe. Vale só naquele dia.';

  @override
  String get rdAppliesAutoBody =>
      'Aplicado quando você começa o primeiro treino do dia, com Desfazer. Só quando seu normal for conhecido (21 noites); até lá a tela Hoje pergunta.';

  @override
  String rdWorkoutHold(int score) {
    return 'Prontidão $score · mesmos pesos da última vez hoje.';
  }

  @override
  String rdWorkoutLighter(int score) {
    return 'Prontidão $score · mais leve hoje: uma série a menos, sem aumento de peso.';
  }

  @override
  String get rdWorkoutHoldPlain => 'Mesmos pesos da última vez hoje.';

  @override
  String get rdWorkoutLighterPlain =>
      'Mais leve hoje: uma série a menos, sem aumento de peso.';

  @override
  String rdWorkoutEasier(int score) {
    return 'Prontidão $score · cardio mais fácil hoje: zona 2, cerca de um quarto mais curto.';
  }

  @override
  String get rdWorkoutEasierPlain =>
      'Cardio mais fácil hoje: zona 2, cerca de um quarto mais curto.';

  @override
  String rdEasedIntervals(int rounds, String work, String main, int zone) {
    return 'Cardio mais fácil hoje: intervalos de $rounds × $work trocados por $main constantes na zona $zone.';
  }

  @override
  String rdEasedShorter(int zone, String after, String before) {
    return 'Cardio mais fácil hoje: zona $zone, $after em vez de $before.';
  }

  @override
  String rdEasedWhy(int score, String change) {
    return 'Prontidão $score · $change';
  }

  @override
  String rdEasedTitle(int zone) {
    return 'Constante · zona $zone';
  }

  @override
  String get rdKeepOriginal => 'Manter original';

  @override
  String rdAutoHeldNotice(String name, int score) {
    return '$name: Prontidão $score, pesos mantidos';
  }

  @override
  String rdAutoLighterNotice(String name, int score) {
    return '$name: Prontidão $score, mais leve';
  }

  @override
  String rdAutoEasierNotice(String name, int score) {
    return '$name: Prontidão $score, mais fácil';
  }

  @override
  String get rdLighterChip => 'Mais leve hoje';

  @override
  String rdSubtitle(String date, String from, String to) {
    return '$date · última noite $from – $to';
  }

  @override
  String get rdWentIntoIt => 'O que entrou na conta';

  @override
  String get rdPartHrv => 'Variabilidade da frequência cardíaca';

  @override
  String get rdPartNightHr => 'Frequência cardíaca noturna';

  @override
  String get rdPartSleep => 'Sono';

  @override
  String get rdPartBody => 'Corpo';

  @override
  String rdWeight(int percent) {
    return '× $percent%';
  }

  @override
  String get rdPts => 'pts';

  @override
  String rdAdds(String points) {
    return 'soma $points';
  }

  @override
  String rdHrvValue(int ms, String kind, int low, int high) {
    return '$ms ms $kind · normal $low–$high ms';
  }

  @override
  String rdHrValue(int bpm, int low, int high) {
    return '$bpm bpm · normal $low–$high bpm';
  }

  @override
  String get rdTyped => 'digitado';

  @override
  String rdSleepValue(int score, String band) {
    return 'Nota de sono $score · $band';
  }

  @override
  String rdBodyValue(int rested, int soreness, int stress) {
    return 'Check-in: descanso $rested, dor $soreness, estresse $stress';
  }

  @override
  String get rdChange => 'Alterar';

  @override
  String get rdLeftOut => 'fora da conta';

  @override
  String get rdNoHrvShared => 'Seu aparelho não compartilha HRV';

  @override
  String get rdNoHeart => 'Sem dados do coração da última noite';

  @override
  String get rdCheckInOff => 'O check-in diário está desativado';

  @override
  String get rdNoCheckIn => 'Sem check-in neste dia';

  @override
  String get rdNoSleepScore => 'Sem nota de sono da última noite';

  @override
  String rdTotalPlain(String exact) {
    return '$exact, sem avisos';
  }

  @override
  String rdTotalMinus(String exact, String off) {
    return '$exact – $off';
  }

  @override
  String rdPenaltyLine(String points, int strain) {
    return '$points a menos pelo Desgaste $strain de ontem, contado porque não há dados do coração.';
  }

  @override
  String get rdWarnings => 'Avisos';

  @override
  String rdWarningsOff(String points) {
    return '–$points pontos';
  }

  @override
  String get rdNoneLastNight => 'Nenhum na última noite';

  @override
  String get rdNoneBody =>
      'Respiração, temperatura e SpO₂ ficaram na sua faixa normal. Os avisos só tiram pontos.';

  @override
  String rdBreathing(String value) {
    return 'Respiração $value /min';
  }

  @override
  String rdTemperatureAbove(String value) {
    return 'Temperatura $value °C acima da sua média';
  }

  @override
  String rdSpo2(String value) {
    return 'SpO₂ $value%';
  }

  @override
  String rdNormalRange(String low, String high) {
    return 'normal $low–$high';
  }

  @override
  String get rdNoHrvNote =>
      'Com base na frequência cardíaca e no sono. Seu aparelho não compartilha HRV.';

  @override
  String get rdLast30 => 'Últimos 30 dias';

  @override
  String rdAverage(int score) {
    return 'média $score';
  }

  @override
  String get rdLegendHigh => 'Alta 67+';

  @override
  String get rdLegendModerate => 'Moderada 34–66';

  @override
  String get rdLegendLow => 'Baixa menos de 34';

  @override
  String get rdNoScore =>
      'Sem Prontidão neste dia. Ela precisa dos seus dados do coração com algumas semanas de noites, ou do check-in da manhã.';

  @override
  String get rdInfo =>
      'A Prontidão diz o quanto seu corpo está recuperado nesta manhã em relação ao seu próprio normal, de 1 a 100: variabilidade da frequência cardíaca, frequência cardíaca noturna, a nota de Sono da última noite e seu check-in, cada um com seu peso. Respiração, temperatura e SpO₂ fora do seu normal tiram pontos; nunca é aconselhamento médico.';

  @override
  String rdTodaysRange(int low, int high) {
    return 'Faixa de hoje $low–$high';
  }

  @override
  String rdTodaysRangeUpTo(int high) {
    return 'Faixa de hoje até $high';
  }

  @override
  String rdPlanInRange(int strain) {
    return 'Plano: cerca de $strain · na faixa';
  }

  @override
  String rdPlanAbove(int strain) {
    return 'Plano: cerca de $strain · acima da faixa de hoje';
  }

  @override
  String rdPlanUnder(int strain) {
    return 'Plano: cerca de $strain · abaixo da faixa';
  }

  @override
  String rdPlanPlain(int strain) {
    return 'Plano de hoje: cerca de $strain';
  }

  @override
  String get rdLinePushingNotRecovering =>
      'Uma semana grande, e você não está se recuperando bem.';

  @override
  String get rdLineOverreachingNotRecovering =>
      'Muito acima da sua semana habitual, e você não está se recuperando bem.';

  @override
  String get rdOnToday => 'Prontidão';

  @override
  String get rdOnTodayHint => 'Ou o cartão de check-in até você responder';

  @override
  String get rdAdjusts => 'A Prontidão ajusta seu treino';

  @override
  String get rdAdjustsHint =>
      'Oferece pesos mantidos ou uma sessão mais leve em um dia mais baixo';

  @override
  String get enEnergy => 'Energia';

  @override
  String get enNeeds => 'Precisa de uma Prontidão e de uma hora de acordar';

  @override
  String get enCheckInAndStress => 'Check-in e estresse';

  @override
  String get enCheckInAndStressHint =>
      'As respostas desta manhã e a linha de estresse';

  @override
  String get enEstimate => 'Estimativa';

  @override
  String get enNow => 'agora';

  @override
  String get enByTonight => 'até a noite';

  @override
  String enCaption(int readiness, String bedtime) {
    return 'Começa na Prontidão $readiness. Até a noite: com o treino feito e o que ainda está planejado, na sua hora de dormir habitual, $bedtime.';
  }

  @override
  String enCaptionDone(int readiness, String bedtime) {
    return 'Começa na Prontidão $readiness. Até a noite: com a atividade de hoje até aqui, na sua hora de dormir habitual, $bedtime.';
  }

  @override
  String enCaptionNoBedtime(int readiness) {
    return 'Começa na Prontidão $readiness. “Até a noite” aparece quando 3 noites derem uma hora de dormir habitual.';
  }

  @override
  String get enInfoIntro =>
      'Uma estimativa do que ainda resta no tanque agora. Começa o dia na sua Prontidão e desce com quatro coisas:';

  @override
  String get enInfoReadiness => 'Prontidão desta manhã';

  @override
  String get enInfoReadinessSub => 'o início';

  @override
  String get enInfoTraining => 'Treino até aqui';

  @override
  String enInfoTrainingSub(int strain) {
    return 'Desgaste $strain × 0,45';
  }

  @override
  String get enInfoStress => 'Estresse';

  @override
  String enInfoStressSub(int answer) {
    return 'resposta $answer: só 3 ou mais tira pontos';
  }

  @override
  String get enInfoStressNone => 'sem check-in hoje: nada é tirado';

  @override
  String get enInfoAwake => 'Horas de vigília';

  @override
  String enInfoAwakeSub(String hours) {
    return '$hours h: 2,5 por hora depois das 8 primeiras';
  }

  @override
  String enInfoNow(String time) {
    return 'Agora, $time';
  }

  @override
  String enInfoTotal(int value) {
    return '= $value';
  }

  @override
  String enInfoMinus(String value) {
    return '−$value';
  }

  @override
  String enInfoTonight(String bedtime, int strain, int value) {
    return '“Até a noite” é a mesma conta na sua hora de dormir habitual, $bedtime, com o Desgaste do que você treinou e do que ainda está planejado: Desgaste $strain, então $value.';
  }

  @override
  String enInfoTonightDone(String bedtime, int strain, int value) {
    return '“Até a noite” é a mesma conta na sua hora de dormir habitual, $bedtime, com o Desgaste da atividade de hoje até aqui: Desgaste $strain, então $value.';
  }

  @override
  String get enInfoTonightNone =>
      '“Até a noite” é a mesma conta na sua hora de dormir habitual. Precisa de pelo menos 3 noites com uma hora de dormir.';

  @override
  String get enInfoFoot => 'Uma estimativa, não uma medição.';

  @override
  String get enGotIt => 'Entendi';

  @override
  String get enInfoLabel => 'Sobre a Energia';

  @override
  String get stTitle => 'Estresse, 14 dias';

  @override
  String stAverage(String value) {
    return 'média $value · 1 calma, 5 muito estresse';
  }

  @override
  String get stToday => 'Hoje';

  @override
  String stChartLabel(int count, String average) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Estresse em 14 dias: $count respostas, média $average',
      one: 'Estresse em 14 dias: $count resposta, média $average',
    );
    return '$_temp0';
  }

  @override
  String get enNeedsCheckIn => 'Precisa do check-in';

  @override
  String get bmRestingHr => 'Frequência cardíaca de repouso';

  @override
  String get bmHrvTitle => 'Variabilidade da frequência cardíaca';

  @override
  String get bmBreathingTitle => 'Frequência respiratória';

  @override
  String get bmTyped => 'digitado';

  @override
  String get bmLogged => 'registrado';

  @override
  String get bmFromCheckIn => 'Digitado no seu check-in da manhã';

  @override
  String bmSubHrv(String kind) {
    return '$kind, durante o sono';
  }

  @override
  String get bmSubResting =>
      'Frequência cardíaca de repouso dos dados de saúde';

  @override
  String get bmSubNight => 'Durante o sono';

  @override
  String get bmSubTemperatureDeviation =>
      'Durante o sono, em relação à linha de base do próprio aparelho';

  @override
  String get bmSubAsleep => 'O sono principal de cada noite';

  @override
  String get bmSubHealthStore => 'Dos dados de saúde';

  @override
  String get bmAboutTitle => 'Sobre este número';

  @override
  String get bmAboutHrv =>
      'A HRV varia de noite para noite com o sono, o treino, as viagens e o estresse; a tendência diz mais que uma única noite. O Apple Health registra SDNN e o Android registra RMSSD, então compare só com a sua própria.';

  @override
  String get bmAboutNightHr =>
      'Sua frequência cardíaca média durante o sono, ou a de repouso quando a noite não tem nenhuma. Alguns batimentos acima do seu normal costumam vir depois de um dia forte, uma refeição tardia ou uma noite curta.';

  @override
  String get bmAboutBreathing =>
      'Respirações por minuto durante o sono, um número que fica estável na maioria das pessoas. Uma noite bem acima do seu normal chama mais atenção que o número em si.';

  @override
  String get bmAboutSpo2 =>
      'Quanto oxigênio seu sangue carrega durante o sono, segundo a medição do seu relógio. Varia pouco de noite para noite, então compare com seu próprio normal.';

  @override
  String get bmAboutTemperature =>
      'Sua temperatura durante o sono, segundo a medição do relógio. Pequenas mudanças em relação ao seu próprio normal dizem mais que o número em si.';

  @override
  String get bmAboutAsleep =>
      'O tempo dormido no sono principal de cada noite, do seu relógio ou da noite que você registrou. Só é marcado abaixo de 90% do sono de que você precisava naquela noite.';

  @override
  String get bmAboutVo2max =>
      'Uma estimativa do seu condicionamento aeróbico, feita pelo seu relógio com caminhadas, corridas e frequência cardíaca. Muda devagar, ao longo de semanas de cardio.';

  @override
  String get bmAboutSteps =>
      'Os passos de cada dia, como os dados de saúde os contam. Os dias variam muito, então a média diz mais que um único dia.';

  @override
  String get bmAboutActiveEnergy =>
      'A energia gasta em movimento, sem contar o repouso, como os dados de saúde a contam. Os dias variam muito, então a média diz mais que um único dia.';

  @override
  String bmSevenDay(String value) {
    return '7 dias $value';
  }

  @override
  String bmNeeded(String value) {
    return 'necessário $value';
  }

  @override
  String bmNormal(String range) {
    return 'normal $range';
  }

  @override
  String bmNoNormalYet(int nights) {
    String _temp0 = intl.Intl.pluralLogic(
      nights,
      locale: localeName,
      other: 'Ainda sem normal · $nights de 7 dias',
      one: 'Ainda sem normal · $nights de 7 dias',
    );
    return '$_temp0';
  }

  @override
  String bmSpanDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dias',
      one: '$count dia',
    );
    return '$_temp0';
  }

  @override
  String bmSpanMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count meses',
      one: '$count mês',
    );
    return '$_temp0';
  }

  @override
  String get bmNoValues => 'Nenhum valor neste período.';

  @override
  String get bmLatest => 'último';

  @override
  String get bmAverage => 'média';

  @override
  String get bmLowest => 'mínimo';

  @override
  String get bmHighest => 'máximo';

  @override
  String get bmDays => 'dias';

  @override
  String bmChartLabel(
    int count,
    String average,
    String lowest,
    String highest,
  ) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count dias com valor, média $average, mínimo $lowest, máximo $highest',
      one:
          '$count dia com valor, média $average, mínimo $lowest, máximo $highest',
    );
    return '$_temp0';
  }

  @override
  String get bmLegendWeek =>
      'Uma barra por semana: a média dos dias dela, com as semanas contadas para trás a partir da última';

  @override
  String get bmLegendNormal =>
      'Seu normal como estava a cada dia: média ± 1 DP dos 60 dias anteriores';

  @override
  String get bmLegendNeeded =>
      'A partir de 90% do sono de que você precisava naquela noite';

  @override
  String get bmLegendWorse => 'Fora do seu normal, para o lado pior';

  @override
  String bmSevenDayAverage(String value) {
    return 'Média de 7 dias $value';
  }

  @override
  String get bmInRange => 'Na sua faixa normal';

  @override
  String get bmBelowNormal => 'Abaixo do seu normal';

  @override
  String get bmAboveNormal => 'Acima do seu normal';

  @override
  String get bmEnoughSleep => 'Sono suficiente';

  @override
  String get bmShortOfSleep => 'Abaixo do sono necessário';

  @override
  String get baTitle => 'Idade biológica';

  @override
  String get baEstimate => 'Estimativa';

  @override
  String get baSubtitle =>
      'Uma estimativa a partir dos seus hábitos de sono, coração e treino';

  @override
  String get baYears => 'anos';

  @override
  String get baYr => 'anos';

  @override
  String baYourAge(int age) {
    return 'sua idade $age';
  }

  @override
  String baUnderAge(String gap, int age) {
    return '$gap anos abaixo da sua idade de $age';
  }

  @override
  String baOverAge(String gap, int age) {
    return '$gap anos acima da sua idade de $age';
  }

  @override
  String baSameAsAge(int age) {
    return 'igual à sua idade de $age';
  }

  @override
  String get baCardFoot =>
      'Dos seus hábitos de sono, coração e treino dos últimos 30 dias.';

  @override
  String baTooLittle(int nights, int needed) {
    String _temp0 = intl.Intl.pluralLogic(
      nights,
      locale: localeName,
      other:
          'Ainda não há dados para estimar: $nights de $needed dias com um valor de sono.',
      one:
          'Ainda não há dados para estimar: $nights de $needed dias com um valor de sono.',
      zero:
          'Ainda não há dados para estimar: são necessários $needed dias com um valor de sono.',
    );
    return '$_temp0';
  }

  @override
  String get baNeedsBirthYear =>
      'Precisa do seu ano de nascimento. Adicione onde se definem suas zonas de frequência cardíaca.';

  @override
  String get baNeedsBirthYearBody =>
      'Precisa do seu ano de nascimento. Adicione em Perfil, na parte Corpo.';

  @override
  String get baNeedsBirthYearShort => 'Precisa do seu ano de nascimento';

  @override
  String get baAddBirthYear => 'Adicione seu ano de nascimento';

  @override
  String baHabitsRead(String gap) {
    return 'Seus hábitos equivalem a $gap.';
  }

  @override
  String baBuiltFrom(String nights, String heart, String checkIns) {
    return 'Feito com os últimos 30 dias: $nights, $heart, $checkIns; o treino, com os últimos 14 dias.';
  }

  @override
  String baNights(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count noites',
      one: '$count noite',
    );
    return '$_temp0';
  }

  @override
  String baHeartDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dias de dados do coração',
      one: '$count dia de dados do coração',
    );
    return '$_temp0';
  }

  @override
  String baCheckIns(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count check-ins',
      one: '$count check-in',
    );
    return '$_temp0';
  }

  @override
  String get baWhatMoves => 'O que a faz mudar';

  @override
  String get baWillUse => 'O que ela vai usar';

  @override
  String get baLeftOut => 'fora da conta';

  @override
  String get baActivity => 'Atividade';

  @override
  String get baStrength => 'Força';

  @override
  String get baStress => 'Estresse';

  @override
  String baSleepInput(String hours) {
    return '$hours h por noite';
  }

  @override
  String baSleepInRange(String hours) {
    return '$hours h por noite, entre 7 e 9';
  }

  @override
  String baHeartInput(String bpm) {
    return '$bpm bpm, média de 30 dias';
  }

  @override
  String baHrvInput(String ms, String expected, int age) {
    return '$ms ms contra $expected esperados aos $age';
  }

  @override
  String baActivityInput(String minutes) {
    return '$minutes min de treino por semana';
  }

  @override
  String baStrengthInput(String days) {
    return 'Musculação $days dias por semana';
  }

  @override
  String get baStrengthOne => 'Musculação 1 dia por semana';

  @override
  String get baStrengthNone => 'Nenhum dia de musculação nos últimos 14';

  @override
  String baStressInput(String value) {
    return 'Média do check-in $value';
  }

  @override
  String get baNeedsSleep => 'Precisa de 7 noites de um relógio ou do check-in';

  @override
  String get baNeedsHeart =>
      'Precisa de um relógio ou de uma frequência cardíaca de repouso digitada no check-in';

  @override
  String get baNeedsHrv =>
      'Precisa de um relógio ou de HRV digitada no check-in';

  @override
  String get baNeedsStress => 'Precisa do check-in';

  @override
  String get baNotEnough => 'Ainda não há dados para estimar';

  @override
  String baNotEnoughBody(int needed, int have) {
    String _temp0 = intl.Intl.pluralLogic(
      have,
      locale: localeName,
      other:
          'Precisa de pelo menos $needed dias com um valor de sono. Você tem $have até agora.',
      one:
          'Precisa de pelo menos $needed dias com um valor de sono. Você tem $have até agora.',
      zero:
          'Precisa de pelo menos $needed dias com um valor de sono. Você não tem nenhum: conecte uma fonte de dados de saúde ou registre sua noite no check-in da manhã.',
    );
    return '$_temp0';
  }

  @override
  String get baCheckInEachMorning => 'Faça um check-in toda manhã';

  @override
  String get baNotMedical =>
      'Não é um número médico. Mostra como seus hábitos mudam; não diz nada sobre sua saúde.';

  @override
  String get baInfo =>
      'Sua idade real mais ou menos alguns anos por hábito: sono, frequência cardíaca de repouso, HRV para sua idade, minutos de treino, dias de musculação e estresse do check-in, com limite de 12 anos para cada lado. É uma estimativa a partir dos seus hábitos das últimas semanas, não uma medição.';

  @override
  String get accountWhatSyncs => 'O que é sincronizado';

  @override
  String get accountWhatSyncsBody =>
      'Com a conta conectada: seus treinos com a frequência cardíaca do cardio, rotinas, programas, planos, exercícios, academias, notas, ajustes, ano de nascimento, peso corporal e medidas.';

  @override
  String accountWhatSyncsHealth(String covers) {
    return 'Só se você ativar: dados de saúde. $covers.';
  }

  @override
  String get accountHealthSync => 'Sincronizar dados de saúde';

  @override
  String get accountHealthSyncCovers =>
      'Sono, frequência cardíaca, HRV, respiração, oxigênio no sangue, temperatura, passos, energia ativa, VO2 máx., notas e check-ins';

  @override
  String get accountHealthAskTitle => 'Sincronizar também os dados de saúde?';

  @override
  String accountHealthAskBody(String store) {
    return 'Assim seus outros aparelhos e a web podem mostrá-los. Isso inclui sono, frequência cardíaca, HRV, respiração, oxigênio no sangue, temperatura, passos, energia ativa e VO2 máx. de $store, suas notas e seus check-ins da manhã, e fica guardado na sua conta. Você pode mudar isso quando quiser no Perfil.';
  }

  @override
  String get accountHealthAskNo => 'Manter neste celular';

  @override
  String get accountHealthOffTitle => 'Os dados de saúde não sincronizam mais';

  @override
  String get accountHealthOffBody =>
      'O que já está na sua conta fica lá. Para excluir, vá em Perfil, Bem-estar e toque em Excluir dados de bem-estar. Isso também exclui os dados neste celular.';

  @override
  String get accountHealthOffOpen => 'Ir para Bem-estar';

  @override
  String get fcRow => 'Foco do app';

  @override
  String get fcWorkouts => 'Treinos';

  @override
  String get fcWorkoutsAndWellness => 'Treinos + Bem-estar';

  @override
  String get fcWellness => 'Bem-estar';

  @override
  String get fcSheetBody =>
      'Muda o que o app mostra. Seus dados ficam como estão.';

  @override
  String get fcCurrent => 'Atual';

  @override
  String get fcWorkoutsHint =>
      'Planeje e registre seus treinos: programas, rotinas, progresso.';

  @override
  String get fcWorkoutsPrograms => 'Programas com semanas e alvos de RIR';

  @override
  String get fcWorkoutsSmart => 'Treinos inteligentes para sua academia';

  @override
  String get fcWorkoutsProgress => 'Progresso e recordes';

  @override
  String get fcAlsoWellness => 'Acompanhar também sono e recuperação';

  @override
  String get fcAlsoWellnessHint =>
      'Prontidão, sono e energia do seu relógio ou de um check-in da manhã. Adiciona a aba Bem-estar.';

  @override
  String get fcKeepWellness => 'Manter a aba Bem-estar';

  @override
  String get fcKeepWellnessHint =>
      'Prontidão, sono e tendências ficam como estão agora.';

  @override
  String get fcWellnessHint =>
      'Sono, prontidão e energia a cada dia, sem registrar treinos.';

  @override
  String get fcWellnessSleep => 'Sono e hora de dormir';

  @override
  String get fcWellnessReadiness =>
      'Prontidão a partir de HRV e frequência cardíaca';

  @override
  String get fcWellnessCheckIn => 'Um check-in da manhã em 3 toques';

  @override
  String get fcSwitch => 'Mudar';

  @override
  String get fcConfirmTitle => 'Mudar para Bem-estar?';

  @override
  String get fcConfirmBody =>
      'As abas Treinos e Progresso serão ocultadas. Seus treinos, rotinas, programas e histórico continuam salvos e sincronizando. Volte quando quiser e tudo estará onde você deixou.';

  @override
  String get fcConfirmNothingDeleted => 'Nada é excluído.';

  @override
  String get fcBusyTitle => 'Há um treino em andamento';

  @override
  String get fcBusyBody =>
      'Finalize ou descarte antes o treino em andamento: ele fica nas abas que seriam ocultadas.';

  @override
  String get fcBusyOpen => 'Abrir treino';

  @override
  String get fcBusyClose => 'Fechar';

  @override
  String get fcWellnessIsFocus => 'O foco deste app é Bem-estar';

  @override
  String get fcWellnessIsFocusHint =>
      'Sempre ativado enquanto o foco do app é Bem-estar';

  @override
  String get fcChange => 'Alterar';

  @override
  String get fcBodyGroup => 'Corpo';

  @override
  String get fcBodyWeight => 'Peso corporal e medidas';

  @override
  String get fcBodyWeightNone => 'Nenhuma pesagem ainda';

  @override
  String get obWelcomeName => 'Sore Today';

  @override
  String get obWelcomeLine =>
      'Treine, descanse e se recupere pelos seus próprios números.';

  @override
  String get obGetStarted => 'Começar';

  @override
  String get obFocusTitle => 'O que você quer do Sore Today?';

  @override
  String get obFocusNote => 'Você pode mudar isso quando quiser no Perfil.';

  @override
  String get obConnectWellnessBody =>
      'O Sore Today lê seu sono, frequência cardíaca, HRV e atividade. Nada é gravado de volta.';

  @override
  String get obReadSleep => 'Sono';

  @override
  String get obReadSleepHint => 'Fases, hora de dormir e de acordar';

  @override
  String get obReadHeart => 'Frequência cardíaca e HRV';

  @override
  String get obReadHeartHint => 'Prontidão em relação ao seu próprio normal';

  @override
  String get obReadActivity => 'Passos e treinos';

  @override
  String get obReadActivityHint => 'Atividade na tela Hoje, Desgaste';

  @override
  String get obReadBody => 'Respiração, oxigênio, temperatura';

  @override
  String get obReadBodyHint => 'Avisos antecipados, se seu relógio os registra';

  @override
  String get obConnectNote =>
      'Os últimos 90 dias são lidos uma vez, para seus números já começarem com histórico.';

  @override
  String get obCheckInWellnessBody =>
      'Três perguntas rápidas. Sem relógio, adicione também a hora de dormir: é pelo check-in que o Sore Today conhece sua noite.';

  @override
  String get obSleepGoalTitle => 'Sua meta de sono';

  @override
  String get obSleepGoalBody =>
      'Define de quanto sono você precisa e sua hora de dormir a cada noite.';

  @override
  String get obSleepGoalSteps => 'De 6 a 10 horas, em passos de 15 minutos';

  @override
  String get obSleepGoalNote =>
      'Dias fortes aumentam um pouco o que você precisa, então algumas noites pedem mais que a meta.';

  @override
  String get obSleepGoalLess => 'Menos sono';

  @override
  String get obSleepGoalMore => 'Mais sono';

  @override
  String get obReadyTitle => 'Tudo pronto';

  @override
  String get obReadyBody => 'Veja o que se preenche, e quando.';

  @override
  String get obReadyReading => 'Lendo 90 dias de dados de sono e coração';

  @override
  String get obReadyReadingHint => 'Você pode seguir enquanto isso';

  @override
  String get obReadyRead => '90 dias de dados de sono e coração lidos';

  @override
  String get obReadyReadHint => 'Seu histórico está aqui';

  @override
  String get obReadyHealth => 'Dados de sono e coração';

  @override
  String get obReadyCheckIn => 'Primeiro check-in amanhã de manhã';

  @override
  String get obReadyCheckInHint => 'Ou agora, para registrar a última noite';

  @override
  String get obReadyNormal => 'Seu normal leva cerca de uma semana';

  @override
  String get obReadyNormalHint =>
      'A Prontidão compara você com você mesmo, a partir de 7 noites';

  @override
  String get obOpenToday => 'Abrir Hoje';

  @override
  String get wlSyncHintWellness =>
      'Lê dados de sono, coração e atividade; pergunta antes de gravar qualquer coisa de volta';

  @override
  String get wtFirstTitle => 'Sua primeira manhã é amanhã';

  @override
  String get wtFirstBodyWatch =>
      'Use seu relógio hoje à noite. Veja o que se preenche, e quando.';

  @override
  String get wtCheckInNow => 'Fazer check-in agora';

  @override
  String get wtNoNightTitle => 'A última noite ainda não chegou';

  @override
  String wtNoNightBodyWatch(String store) {
    return 'Aparece quando seu relógio sincronizar com $store.';
  }

  @override
  String get wtNoNightBodyCheckIn =>
      'Faça o check-in para registrar a última noite e ter o número de hoje.';

  @override
  String get wtSetupEyebrow => 'Primeiros passos';

  @override
  String get wtSetupTitle => 'Escolha como o Sore Today conhece seu dia';

  @override
  String get wtSetupBody =>
      'Um dos dois basta. Os dois juntos dão a visão mais completa.';

  @override
  String wtSetupConnect(String store) {
    return 'Conectar $store';
  }

  @override
  String get wtSetupConnectHint =>
      'Sono, frequência cardíaca, HRV e passos do seu relógio ou celular';

  @override
  String get wtSetupCheckIn => 'Ativar o check-in da manhã';

  @override
  String get wtSetupCheckInHint =>
      'Três toques por dia; sem relógio, também a hora de dormir';

  @override
  String get wtFeelTitle => 'Como você se sente nesta manhã?';

  @override
  String get wtFeelBody => 'Três toques. O número se atualiza.';

  @override
  String get wtFactSleep => 'Sono';

  @override
  String wtFactSleepValue(int score, String time) {
    return '$score · $time';
  }

  @override
  String get wtFactHrv => 'HRV';

  @override
  String wtFactHrvValue(int value) {
    return '$value ms';
  }

  @override
  String get wtFactNightHr => 'FC noturna';

  @override
  String wtFactNightHrValue(int value) {
    return '$value bpm';
  }

  @override
  String get wtFactRested => 'Descanso';

  @override
  String get wtFactStress => 'Estresse';

  @override
  String get wtLineBodySignals =>
      'Seu corpo dá sinais de desgaste. Pegue leve hoje e durma cedo.';

  @override
  String get wtLineLow =>
      'Prontidão baixa. Um dia leve e dormir cedo são o que mais ajuda.';

  @override
  String get wtLineOverreaching =>
      'Uma semana grande ficou para trás. Hoje a prioridade é a recuperação.';

  @override
  String wtLineSleepDebt(String time) {
    return 'Falta sono. Tente estar na cama até $time.';
  }

  @override
  String get wtLineSleepDebtNoTime =>
      'Falta sono. Dormir cedo é o que mais ajuda.';

  @override
  String get wtLineBouncedBack =>
      'De volta a alta. Um bom dia para um esforço maior.';

  @override
  String get wtTonight => 'Hoje à noite';

  @override
  String wtInBedBy(String time) {
    return 'Na cama até $time';
  }

  @override
  String wtNeedTonight(String time) {
    return '$time de sono';
  }

  @override
  String wtTonightFor(String time) {
    return 'para $time de sono';
  }

  @override
  String wtTonightDebt(String time) {
    return 'déficit $time';
  }

  @override
  String get wtTonightNoDebt => 'sem déficit de sono';

  @override
  String get wtActivity => 'Atividade de hoje';

  @override
  String get wtSteps => 'Passos';

  @override
  String get wtActiveEnergy => 'Energia ativa';

  @override
  String get wtKcal => 'kcal';

  @override
  String wtStrainSoFar(int value) {
    return 'Desgaste $value';
  }

  @override
  String get wtLogActivity => 'Registrar uma atividade';

  @override
  String get wtBody => 'Corpo';

  @override
  String get wtSoreness => 'Dor muscular';

  @override
  String get wtYourCheckIn => 'seu check-in';

  @override
  String get wtBodyWeight => 'Peso corporal';

  @override
  String get wtNoWeight => 'Nenhuma pesagem ainda';

  @override
  String get wtWeek => 'Esta semana';

  @override
  String get wtWeekKey => 'Ponto: Prontidão · número: horas de sono';

  @override
  String get wtConnectTitle => 'Dados medidos de sono e coração';

  @override
  String wtConnectBody(String store) {
    return 'Conecte $store para adicionar fases do sono, HRV e passos do seu relógio ou celular.';
  }

  @override
  String get wtConnect => 'Conectar';

  @override
  String get wtNotNow => 'Agora não';

  @override
  String get wtOpenTitle => 'Ainda há um treino aberto';

  @override
  String wtOpenBody(String name) {
    return '$name está em andamento. Encerre para salvar no histórico; os treinos ficam ocultos no foco Bem-estar.';
  }

  @override
  String get wtTrackLive => 'Acompanhe ao vivo no foco Treinos';

  @override
  String get wtTonightSetting => 'Hoje à noite';

  @override
  String get wtTonightSettingHint =>
      'Sua hora de dormir e o déficit de sono para hoje à noite';

  @override
  String get wtActivitySetting => 'Atividade de hoje';

  @override
  String get wtActivitySettingHint =>
      'Passos, energia ativa e as sessões de hoje';

  @override
  String get wtrOverline => 'Tendências e histórico';

  @override
  String wtrAverageDays(int days) {
    return 'Média de $days dias';
  }

  @override
  String wtrAverageMonths(int months) {
    return 'Média de $months meses';
  }

  @override
  String wtrNormal(int low, int high) {
    return 'normal $low–$high';
  }

  @override
  String get wtrNoneInRange => 'Nenhum dia neste período';

  @override
  String get wtrOneDay => 'A linha começa com um segundo dia';

  @override
  String get wtrSleepScore => 'Nota de sono';

  @override
  String wtrActiveDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dias ativos',
      one: '$count dia ativo',
      zero: 'Nenhum treino',
    );
    return '$_temp0';
  }

  @override
  String get wtrSleepTiming => 'Horário do sono';

  @override
  String get wtrSleepTimingDetail => 'da hora de dormir à de acordar';

  @override
  String wtrAsleepAgainst(String asleep, String needed) {
    return '$asleep de sono · $needed necessárias';
  }

  @override
  String get wtrNoNights => 'Nenhuma noite neste período';

  @override
  String wtrBedtimeSpread(int minutes) {
    return 'Dormir ±$minutes min';
  }

  @override
  String wtrWakeSpread(int minutes) {
    return 'Acordar ±$minutes min';
  }

  @override
  String wtrBankShort(String time) {
    return 'Banco: $time a menos';
  }

  @override
  String wtrBankAhead(String time) {
    return 'Banco: $time a mais';
  }

  @override
  String get wtrBankEven => 'Banco em equilíbrio';

  @override
  String get wtrCheckIn => 'Check-in';

  @override
  String get wtrCheckInDetail => '1 = baixo · 5 = alto';

  @override
  String get wtrBodyNote => 'Peso, medidas, fotos';

  @override
  String get wtrLatest => 'último';

  @override
  String get wtrDays => 'Dias';

  @override
  String wtrDayScores(String readiness, String sleep) {
    return 'P $readiness · S $sleep';
  }

  @override
  String wtrDayScoresSpoken(String readiness, String sleep) {
    return 'Prontidão $readiness, Sono $sleep';
  }

  @override
  String get wtrCheckedIn => 'Check-in feito';

  @override
  String get wtrNoCheckIn => 'Sem check-in';

  @override
  String wtrShowAll(int count) {
    return 'Mostrar todos ($count)';
  }

  @override
  String get wtrDaySubtitle => 'Um dia do histórico';

  @override
  String get wtrActivity => 'Atividade';

  @override
  String wtrSteps(String steps) {
    return '$steps passos';
  }

  @override
  String wtrKcal(String kcal) {
    return '$kcal kcal';
  }

  @override
  String coachManagesPlan(String coach) {
    return '$coach gerencia seu plano';
  }

  @override
  String get coachManagesPlanBody =>
      'Seu treinador altera seus programas, rotinas e sessões planejadas. Você registra os treinos e avança no programa como sempre.';

  @override
  String get coachPlanReadOnly => 'Só seu treinador pode alterar isto';

  @override
  String coachChangeNotKept(String coach) {
    return 'Alteração não mantida: $coach gerencia seu plano';
  }

  @override
  String get coachChangeNotKeptNoName =>
      'Alteração não mantida: seu treinador gerencia seu plano';

  @override
  String get obServerTitle => 'Onde seus dados ficam';

  @override
  String get obServerHint => 'Você pode mudar isso depois em Ajustes, Conta.';

  @override
  String get serverDeviceOnly => 'Só este aparelho';

  @override
  String get serverDeviceOnlyHint =>
      'Sem conta. Seus treinos ficam neste celular; um arquivo de backup os mantém seguros.';

  @override
  String get serverDefault => 'Servidor do Sore Today';

  @override
  String get serverDefaultHint =>
      'Sincronização entre aparelhos, o portal web, MCP e a API. Em seguida você entra na conta.';

  @override
  String get serverOther => 'Outro servidor';

  @override
  String get serverOtherHint =>
      'Um servidor do Sore Today mantido por outra pessoa. Você digita o endereço dele.';

  @override
  String serverOtherCurrent(String name, String host) {
    return '$name · $host';
  }

  @override
  String get serverAddressTitle => 'Endereço do servidor';

  @override
  String get serverAddressBody =>
      'O endereço da API do servidor, como o operador passou para você.';

  @override
  String get serverAddressHint => 'soretoday.example.com';

  @override
  String get serverAddressCheck => 'Verificar servidor';

  @override
  String serverConfirmTitle(String name) {
    return 'Conectar a $name?';
  }

  @override
  String serverConfirmBody(String host) {
    return '$host vai guardar sua conta e os treinos que você sincronizar. Em seguida você entra na conta lá.';
  }

  @override
  String get serverConfirm => 'Conectar';

  @override
  String get serverBack => 'Voltar';

  @override
  String get serverProblemEmpty => 'Digite o endereço do servidor.';

  @override
  String get serverProblemInvalid => 'Isto não é um endereço de servidor.';

  @override
  String get serverProblemInsecure =>
      'Este servidor não usa https. Só servidores seguros podem ser adicionados.';

  @override
  String get serverProblemUnreachable =>
      'Nenhum servidor do Sore Today respondeu neste endereço.';

  @override
  String get serverProblemTooNew =>
      'Este servidor precisa de uma versão mais nova do app. Atualize o Sore Today e tente de novo.';

  @override
  String get serverProblemTooOld =>
      'Este servidor roda uma versão do Sore Today que este app não aceita mais.';

  @override
  String get serverProblemNoSignIn =>
      'Este servidor não permite que o app entre na conta.';

  @override
  String serverSwitchTitle(String name) {
    return 'Sair de $name?';
  }

  @override
  String serverSwitchBody(String name) {
    return 'Você sai da conta em $name. Seus treinos ficam neste celular e vão para o novo lugar quando você entrar lá.';
  }

  @override
  String serverSwitchToDeviceBody(String name) {
    return 'Você sai da conta em $name. Seus treinos ficam neste celular e nada mais é sincronizado. O que $name já guarda fica lá.';
  }

  @override
  String get serverSwitch => 'Mudar';

  @override
  String serverSignInTitle(String name) {
    return 'Entrar em $name';
  }

  @override
  String get serverSignInBody =>
      'Seus treinos neste celular sobem assim que você entrar.';

  @override
  String get serverSignInLater => 'Agora não';

  @override
  String get accountServerTitle => 'Onde seus dados ficam';

  @override
  String get serverPageIntro =>
      'Um lugar por vez. Mudar tira você da conta no servidor antigo; seus treinos ficam neste celular.';

  @override
  String get accountSyncNotAllowed =>
      'Esta conta não sincroniza com este servidor. Seus treinos ficam neste celular.';

  @override
  String accountNotAllowedOpen(String name) {
    return 'Abrir a página da conta em $name';
  }

  @override
  String get shareLinkProgram => 'Link do programa';

  @override
  String get shareLinkRoutines => 'Link das rotinas';

  @override
  String get shareMyLinks => 'Meus links';

  @override
  String get sharePasteLink => 'Abrir um link';

  @override
  String linkSheetTitle(String name) {
    return 'Link de “$name”';
  }

  @override
  String get linkMaking => 'Criando o link…';

  @override
  String get linkCopy => 'Copiar';

  @override
  String get linkCopied => 'Link copiado';

  @override
  String get linkShare => 'Compartilhar link';

  @override
  String get linkListed => 'Listar na biblioteca pública';

  @override
  String get linkListedOn => 'Qualquer pessoa pode encontrar na biblioteca.';

  @override
  String get linkListedOff => 'Só quem tem o link pode abrir.';

  @override
  String linkSnapshot(String date) {
    return 'Mostra o plano como estava em $date';
  }

  @override
  String get linkRefresh => 'Atualizar';

  @override
  String get linkRefreshed => 'O link mostra o plano como está agora';

  @override
  String get linkRevoke => 'Revogar link';

  @override
  String linkRevokeTitle(String name) {
    return 'Revogar o link de “$name”?';
  }

  @override
  String get linkRevokeBody =>
      'A página para de funcionar para todos que têm o link. Planos já adicionados ficam onde estão.';

  @override
  String get linkRevoked => 'Link revogado';

  @override
  String get linkNeedsAccount =>
      'Os links ficam em um servidor. Entre em uma conta para criar um ou compartilhe o plano como arquivo.';

  @override
  String get linkNotAllowed =>
      'Esta conta não pode publicar neste servidor. Você ainda pode compartilhar o plano como arquivo.';

  @override
  String get linkShareFile => 'Compartilhar como arquivo';

  @override
  String get linkFailed =>
      'Não foi possível criar o link. Verifique sua conexão e tente de novo.';

  @override
  String get linkNotOnServer =>
      'Este plano ainda não está no servidor. Espere sincronizar e tente de novo.';

  @override
  String get linkQrLabel => 'QR code do link';

  @override
  String get myLinksIntro =>
      'Links públicos dos seus planos. Qualquer pessoa com um link pode abrir a página e adicionar o plano.';

  @override
  String get myLinksEmpty => 'Nenhum link ainda';

  @override
  String get myLinksListed => 'Na biblioteca';

  @override
  String get myLinksLinkOnly => 'Só com o link';

  @override
  String get myLinksFailed => 'Não foi possível carregar seus links.';

  @override
  String get pasteLinkTitle => 'Abrir um plano compartilhado';

  @override
  String get pasteLinkBody =>
      'Cole o link que alguém enviou para você. Funciona para um plano em qualquer servidor do Sore Today.';

  @override
  String get pasteLinkHint => 'https://…/p/…';

  @override
  String get pasteLinkPaste => 'Colar';

  @override
  String get pasteLinkOpen => 'Abrir';

  @override
  String get pasteLinkInvalid =>
      'Isto não é um link de um plano compartilhado.';

  @override
  String get sharedPlanTitle => 'Plano compartilhado';

  @override
  String sharedPlanBy(String author) {
    return 'Por $author';
  }

  @override
  String sharedPlanWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count semanas',
      one: '$count semana',
    );
    return '$_temp0';
  }

  @override
  String get sharedPlanAdd => 'Adicionar aos meus planos';

  @override
  String get sharedPlanAddBody =>
      'Uma cópia é adicionada junto aos seus planos. Uma rotina ou programa que você já adicionou por este link é atualizado.';

  @override
  String get sharedPlanManaged =>
      'Seu treinador gerencia seu plano, então é ele quem adiciona planos. Envie este link a ele.';

  @override
  String get sharedPlanGone =>
      'Este link não funciona mais. O dono o tirou do ar, ou o endereço está errado.';

  @override
  String get sharedPlanUnreachable =>
      'Não foi possível carregar o plano. Verifique sua conexão e tente de novo.';

  @override
  String get sharedPlanUnsupported =>
      'Este plano precisa de uma versão mais nova do app.';

  @override
  String get sharedPlanRetry => 'Tentar de novo';

  @override
  String get sharedPlanReport => 'Denunciar este plano';

  @override
  String sharedPlanReportByHand(String address) {
    return 'Não há app de e-mail aqui. Escreva para $address';
  }

  @override
  String get myLinksProgram => 'Programa';

  @override
  String get myLinksRoutines => 'Rotinas';

  @override
  String get linkWhoSees => 'Quem pode abrir';

  @override
  String dayNoteFrom(String coach) {
    return 'Nota de $coach';
  }

  @override
  String get dayNoteFromCoach => 'Nota do seu treinador';

  @override
  String get dayNoteMarkRead => 'Marcar como lida';

  @override
  String get dayNoteRead => 'Lida';

  @override
  String get coachModeTitle => 'Sou treinador';

  @override
  String get coachModeHint =>
      'Mostra seus alunos aqui, com os planos deles, notificações e links de convite';

  @override
  String coachModeOnWithClients(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ativado enquanto você treina $count alunos',
      one: 'Ativado enquanto você treina $count aluno',
    );
    return '$_temp0';
  }

  @override
  String get coachPageTitle => 'Seu treinador';

  @override
  String get coachPageRow => 'Treinador';

  @override
  String coachSince(String date) {
    return 'Seu treinador desde $date';
  }

  @override
  String get coachTodayNote => 'Hoje';

  @override
  String get coachNoNoteToday => 'Nenhuma nota para hoje.';

  @override
  String get coachEnd => 'Encerrar acompanhamento';

  @override
  String coachEndTitle(String coach) {
    return 'Encerrar o acompanhamento com $coach?';
  }

  @override
  String get coachEndBody =>
      'Seu treinador perde o acesso aos seus treinos e é avisado. Seu plano e seus treinos ficam como estão.';

  @override
  String get coachEnded => 'Acompanhamento encerrado';

  @override
  String get coachEndFailed =>
      'Não foi possível encerrar o acompanhamento. Verifique a conexão e tente de novo.';

  @override
  String get inviteTitle => 'Convite de treinador';

  @override
  String inviteFrom(String coach) {
    return '$coach quer ser seu treinador';
  }

  @override
  String get inviteBody =>
      'Seu treinador planeja seus treinos e vê seus treinos e seu peso corporal. Sono, prontidão, check-ins e medidas corporais continuam privados, só para você.';

  @override
  String get inviteAccept => 'Aceitar';

  @override
  String inviteAccepted(String coach) {
    return '$coach agora é seu treinador';
  }

  @override
  String get inviteInvalid =>
      'Este convite não vale mais. Peça um novo link ao seu treinador.';

  @override
  String get inviteNeedsAccount =>
      'Entre na sua conta em Ajustes para aceitar o convite.';

  @override
  String get inviteOwn => 'Este é o seu próprio link de convite.';

  @override
  String programStartsOn(String date) {
    return 'Começa: $date';
  }

  @override
  String get programNotStarted => 'O programa ainda não começou';

  @override
  String get startProgramNow => 'Começar agora';

  @override
  String get startProgramNowHint => 'Em vez disso, começar hoje';

  @override
  String linkChooseButton(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Criar link de $count rotinas',
      one: 'Criar link de $count rotina',
      zero: 'Escolha rotinas',
    );
    return '$_temp0';
  }

  @override
  String myLinksCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count links',
      one: '$count link',
      zero: 'Links',
    );
    return '$_temp0';
  }

  @override
  String get settingsAboutSource => 'Código-fonte';

  @override
  String settingsAboutSourceHint(String address) {
    return 'AGPL-3.0 · $address';
  }

  @override
  String liveRecordNotice(String exercise, String weight) {
    return 'Novo recorde · $exercise · $weight';
  }

  @override
  String get liveRecordExercise => 'este exercício';

  @override
  String get liveRecordMedal => 'Recorde pessoal';

  @override
  String get exRepRecords => 'Recordes por reps';

  @override
  String get exRepRecordsHint =>
      'O maior peso feito para cada número de reps. Uma série conta para as reps dela e para todas as contagens menores.';

  @override
  String exRepRecordFrom(int reps) {
    return 'de $reps reps';
  }

  @override
  String get histDoAgain => 'Fazer de novo';

  @override
  String get workoutNoteAdd => 'Adicionar uma nota a este treino';

  @override
  String get workoutNoteTitle => 'Nota do treino';

  @override
  String get workoutNoteHint => 'Como foi, o que mudar na próxima vez';

  @override
  String get workoutNoteSave => 'Salvar nota';

  @override
  String get rtRoutineNote => 'Nota da rotina';

  @override
  String get rtRoutineNoteHint => 'Aparece no topo de cada treino desta rotina';

  @override
  String get coachClientsRow => 'Alunos';

  @override
  String coachClientsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count alunos',
      one: '$count aluno',
      zero: 'Nenhum aluno ainda',
    );
    return '$_temp0';
  }

  @override
  String get coachClientsTitle => 'Alunos';

  @override
  String get coachClientsEmpty =>
      'Nenhum aluno ainda. Envie um link de convite pela área de acompanhamento na web.';

  @override
  String get coachOffline =>
      'Precisa de conexão. Mostrando o que foi carregado por último.';

  @override
  String get coachOfflineEmpty =>
      'Precisa de conexão. Seus alunos são carregados do servidor da sua conta.';

  @override
  String get coachActivity => 'Atividade';

  @override
  String get coachActivityEmpty => 'Nada nos últimos 14 dias.';

  @override
  String coachFeedFinished(String client, String title) {
    return '$client finalizou $title';
  }

  @override
  String coachFeedMissed(String client, String title) {
    return '$client perdeu $title';
  }

  @override
  String get coachFeedMissedSession => 'uma sessão planejada';

  @override
  String coachRecords(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count recordes',
      one: '$count recorde',
    );
    return '$_temp0';
  }

  @override
  String coachLastWorkout(String title, String when) {
    return 'Último: $title, $when';
  }

  @override
  String get coachNoWorkoutYet => 'Nenhum treino ainda';

  @override
  String coachWeekDone(int done, int planned) {
    return '$done de $planned feitos nesta semana';
  }

  @override
  String coachWeekDoneUnplanned(int done) {
    String _temp0 = intl.Intl.pluralLogic(
      done,
      locale: localeName,
      other: '$done treinos nesta semana',
      one: '$done treino nesta semana',
      zero: 'Nada feito nesta semana',
    );
    return '$_temp0';
  }

  @override
  String coachProgramWeek(String name, int week, int weeks) {
    return '$name · semana $week de $weeks';
  }

  @override
  String coachProgramWeekOpen(String name, int week) {
    return '$name · semana $week';
  }

  @override
  String get coachProgramPaused => 'Pausado';

  @override
  String get coachProgramEndsSoon => 'Termina em breve';

  @override
  String get coachNoProgram => 'Nenhum programa ativo';

  @override
  String get clientThisWeek => 'Esta semana';

  @override
  String get clientRecentWorkouts => 'Treinos recentes';

  @override
  String get clientNoRecentWorkouts =>
      'Nenhum treino finalizado nas últimas cinco semanas.';

  @override
  String get clientWorkoutOpen => 'Não finalizado';

  @override
  String get clientDayMissed => 'Perdido';

  @override
  String get clientNoteUnread => 'Ainda não lida';

  @override
  String get clientAddDayNote => 'Adicionar nota';

  @override
  String get clientPrivateNotes => 'Notas privadas';

  @override
  String get clientPrivateNotesHint => 'Só você vê estas notas.';

  @override
  String get clientAddPrivateNote => 'Adicionar uma nota privada';

  @override
  String get clientNoPrivateNotes => 'Nenhuma nota privada ainda.';

  @override
  String dayNoteEditorTitle(String day) {
    return 'Nota: $day';
  }

  @override
  String dayNoteEditorHint(String client) {
    return 'O que $client deve saber para este dia?';
  }

  @override
  String get dayNoteDelete => 'Excluir nota';

  @override
  String get privateNoteEditorTitle => 'Nota privada';

  @override
  String get privateNoteEditorHint => 'Só você vê esta nota';

  @override
  String get privateNoteDelete => 'Excluir nota';

  @override
  String get coachSaveFailed =>
      'Não foi salvo. Verifique a conexão e tente de novo.';

  @override
  String get clientEnd => 'Encerrar acompanhamento';

  @override
  String clientEndTitle(String name) {
    return 'Encerrar o acompanhamento de $name?';
  }

  @override
  String get clientEndBody =>
      'O plano e os treinos continuam sendo do aluno. Você deixa de vê-los e de alterar o plano, e o aluno é avisado.';

  @override
  String clientEnded(String name) {
    return 'Você não acompanha mais $name';
  }

  @override
  String get clientWorkout => 'Treino';

  @override
  String get clientExercise => 'Exercício';

  @override
  String get clientExerciseSkipped => 'Pulado';

  @override
  String clientExercises(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count exercícios',
      one: '$count exercício',
      zero: 'Nenhum exercício',
    );
    return '$_temp0';
  }

  @override
  String get clientNoExercises => 'Nenhum exercício';

  @override
  String get clientNoSets => 'Nenhuma série registrada';

  @override
  String clientSets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count séries',
      one: '$count série',
      zero: 'Nenhuma série',
    );
    return '$_temp0';
  }

  @override
  String clientWorkSets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count séries de trabalho',
      one: '$count série de trabalho',
    );
    return '$_temp0';
  }

  @override
  String clientSetRir(String rir) {
    return 'RIR $rir';
  }

  @override
  String get clientRecordHeaviest => 'Maior peso';

  @override
  String get clientRecordOneRepMax => 'Melhor 1RM estimado';

  @override
  String get clientRecordReps => 'Mais reps';

  @override
  String get clientRecordVolume => 'Melhor volume em uma sessão';

  @override
  String get clientRecordTime => 'Maior tempo';

  @override
  String get clientRecordDistance => 'Maior distância';

  @override
  String get clientMonth => 'Mês';

  @override
  String get clientMonthBack => 'Mês anterior';

  @override
  String get clientMonthNext => 'Próximo mês';

  @override
  String get clientLegendDone => 'Feito';

  @override
  String get clientLegendNote => 'Nota';

  @override
  String get clientPlanSession => 'Planejar uma sessão';

  @override
  String get clientPlanTitle => 'Plano';

  @override
  String clientPlanOf(String name) {
    return 'Plano de $name';
  }

  @override
  String get clientPlanLoading => 'Programas e rotinas';

  @override
  String clientPlanCounts(int programs, int routines) {
    String _temp0 = intl.Intl.pluralLogic(
      programs,
      locale: localeName,
      other: '$programs programas',
      one: '$programs programa',
      zero: 'Nenhum programa',
    );
    String _temp1 = intl.Intl.pluralLogic(
      routines,
      locale: localeName,
      other: '$routines rotinas',
      one: '$routines rotina',
      zero: 'nenhuma rotina',
    );
    return '$_temp0 · $_temp1';
  }

  @override
  String clientFollowing(String program) {
    return 'Seguindo $program';
  }

  @override
  String get clientFollowingNow => 'Seguindo agora';

  @override
  String get clientPrograms => 'Programas';

  @override
  String get clientRoutines => 'Rotinas';

  @override
  String get clientNoPrograms => 'Nenhum programa';

  @override
  String get clientNoRoutines => 'Nenhuma rotina';

  @override
  String get clientFolderEmpty => 'Nenhuma rotina nesta pasta';

  @override
  String clientProgramShape(int weeks, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      weeks,
      locale: localeName,
      other: '$weeks semanas',
      one: '$weeks semana',
      zero: 'Semanas não definidas',
    );
    String _temp1 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days dias',
      one: '$days dia',
    );
    return '$_temp0 · $_temp1';
  }

  @override
  String get clientPlanEditHint =>
      'Para mudar o conteúdo de um programa ou rotina, edite sua própria cópia e envie de novo. A cópia do aluno é atualizada, não duplicada.';

  @override
  String get clientRemove => 'Remover do plano';

  @override
  String clientRemoveTitle(String name) {
    return 'Remover $name?';
  }

  @override
  String get clientRemoveBody =>
      'Sai do plano do aluno. Os treinos já feitos com ele ficam.';

  @override
  String clientRemoved(String name) {
    return 'Removido: $name';
  }

  @override
  String get clientRunTitle => 'Programa';

  @override
  String clientRunCycle(int cycle) {
    return 'Ciclo $cycle';
  }

  @override
  String clientRunStarted(String day) {
    return 'começou: $day';
  }

  @override
  String clientRunStarts(String day) {
    return 'começa: $day';
  }

  @override
  String get clientRunPaused => 'pausado';

  @override
  String get clientRunPause => 'Pausar';

  @override
  String get clientRunResume => 'Retomar';

  @override
  String get clientRunStop => 'Parar';

  @override
  String get clientRunPausedDone => 'Programa pausado';

  @override
  String get clientRunResumed => 'Programa retomado';

  @override
  String get clientRunStopped => 'Programa parado';

  @override
  String get clientRunStartTitle => 'Começar um programa';

  @override
  String get clientRunSwitchTitle => 'Mudar para outro programa';

  @override
  String get clientRunProgram => 'Programa';

  @override
  String get clientRunStartsOn => 'Começa em';

  @override
  String get clientRunRestart => 'Da semana 1';

  @override
  String get clientRunStart => 'Começar';

  @override
  String get clientRunSwitch => 'Mudar';

  @override
  String get clientRunStartedDone => 'Programa iniciado';

  @override
  String get coachAccept => 'Aceitar';

  @override
  String get coachDecline => 'Recusar';

  @override
  String get coachAccepted => 'Pedido aceito';

  @override
  String get coachDeclined => 'Pedido recusado';

  @override
  String get coachWithdraw => 'Retirar';

  @override
  String get coachWithdrawn => 'Pedido retirado';

  @override
  String get coachRequestsIncoming => 'Pedidos para você';

  @override
  String get coachRequestsSent => 'Pedidos que você enviou';

  @override
  String coachRequestFrom(String coach) {
    return '$coach quer ser seu treinador';
  }

  @override
  String coachRequestTo(String client) {
    return 'Aguardando a resposta de $client';
  }

  @override
  String get coachRequestExists =>
      'Já existe um pedido ou link com este membro';

  @override
  String get coachRequestGone => 'Este pedido já foi respondido';

  @override
  String get coachCycle => 'Você já treina esta pessoa';

  @override
  String get coachMemberNotFound => 'Nenhum membro tem esse ID';

  @override
  String get coachMemberInvalid => 'Isso não é um ID de membro';

  @override
  String get coachMemberSelf => 'Esse é o seu próprio ID de membro';

  @override
  String get coachMemberHasCoach => 'Este membro já tem um treinador';

  @override
  String get coachOfflineChange => 'Precisa de conexão. Nada foi alterado.';

  @override
  String get coachGivePlan => 'Enviar um plano';

  @override
  String get coachInvite => 'Convidar';

  @override
  String get coachInviteLink => 'Link de convite';

  @override
  String get coachInviteLinkHint =>
      'Mostre o QR code ou envie o link. Quem abrir com a conta conectada vira seu aluno depois de confirmar.';

  @override
  String get coachInviteMake => 'Criar um link de convite';

  @override
  String get coachInvitesOpen => 'Links abertos';

  @override
  String coachInviteDates(String made, String ends) {
    return 'Criado $made · termina $ends';
  }

  @override
  String get coachInviteRevoke => 'Revogar';

  @override
  String get coachInviteRevoked => 'Link revogado';

  @override
  String get coachInviteMember => 'Por ID de membro';

  @override
  String get coachInviteMemberHint =>
      'Peça ao aluno o ID de membro que está no Perfil dele. Ele responde ao pedido no app ou na web.';

  @override
  String get coachInviteSend => 'Enviar pedido';

  @override
  String get coachInviteSent => 'Pedido enviado';

  @override
  String get coachInviteSheetTitle => 'Seu link de convite';

  @override
  String coachInviteSheetBody(String day) {
    return 'Funciona uma vez, até $day.';
  }

  @override
  String get coachInviteQr => 'QR code do link de convite';

  @override
  String get coachNotifications => 'Notificações';

  @override
  String get coachNotificationsEmpty => 'Nada ainda';

  @override
  String get coachReadAll => 'Marcar todas como lidas';

  @override
  String coachUnread(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count não lidas',
      one: '$count não lida',
    );
    return '$_temp0';
  }

  @override
  String get coachSomeone => 'Alguém';

  @override
  String coachNoteRequest(String who) {
    return '$who enviou a você um pedido de acompanhamento';
  }

  @override
  String coachNoteJoined(String who) {
    return '$who agora é seu aluno';
  }

  @override
  String coachNoteDeclined(String who) {
    return '$who recusou seu pedido de acompanhamento';
  }

  @override
  String coachNoteCoachEnded(String who) {
    return '$who encerrou o acompanhamento';
  }

  @override
  String coachNoteLeft(String who) {
    return '$who saiu do acompanhamento';
  }

  @override
  String coachNoteFinished(String who, String title) {
    return '$who finalizou $title';
  }

  @override
  String coachNoteFinishedRecords(String who, String title, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count recordes',
      one: '$count recorde',
    );
    return '$who finalizou $title com $_temp0';
  }

  @override
  String get coachNoteAWorkout => 'um treino';

  @override
  String get coachNoteOther => 'Novidade no acompanhamento';

  @override
  String coachPlannedOn(String day) {
    return 'Planejado: $day';
  }

  @override
  String get giveWhat => 'O quê';

  @override
  String get giveTo => 'Para';

  @override
  String get giveProgram => 'Programa';

  @override
  String get giveRoutines => 'Rotinas';

  @override
  String get giveFolder => 'Pasta';

  @override
  String get giveNoPrograms => 'Você ainda não tem programas próprios';

  @override
  String get giveNoRoutines => 'Você ainda não tem rotinas';

  @override
  String get giveNoFolders => 'Você ainda não tem pastas';

  @override
  String get giveAgainHint =>
      'Cada aluno recebe a própria cópia. Enviar o mesmo de novo atualiza a cópia.';

  @override
  String giveToClients(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Enviar para $count alunos',
      one: 'Enviar para $count aluno',
      zero: 'Escolha alunos',
    );
    return '$_temp0';
  }

  @override
  String giveDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Enviado para $count alunos',
      one: 'Enviado para $count aluno',
    );
    return '$_temp0';
  }

  @override
  String givePrograms(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count programas',
      one: '$count programa',
    );
    return '$_temp0';
  }

  @override
  String giveRoutinesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rotinas',
      one: '$count rotina',
    );
    return '$_temp0';
  }

  @override
  String giveFolders(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pastas',
      one: '$count pasta',
    );
    return '$_temp0';
  }

  @override
  String get giveClose => 'Pronto';

  @override
  String plannedSheetTitle(String day) {
    return 'Plano: $day';
  }

  @override
  String get plannedStrength => 'Força';

  @override
  String get plannedCardio => 'Cardio';

  @override
  String get plannedRoutine => 'Rotina';

  @override
  String get plannedNoRoutines =>
      'O aluno não tem rotinas. Envie uma ou dê um nome à sessão abaixo.';

  @override
  String get plannedCardioType => 'Tipo';

  @override
  String get plannedTitle => 'Título';

  @override
  String get plannedMinutes => 'Minutos';

  @override
  String get plannedRemove => 'Remover sessão';

  @override
  String get plannedRemoveTitle => 'Remover esta sessão?';

  @override
  String get plannedRemoveBody =>
      'Sai da semana do aluno. Os treinos já feitos com ela ficam.';

  @override
  String get plannedRemoved => 'Sessão removida';

  @override
  String get plannedSaved => 'Sessão salva';

  @override
  String skipLeftoverTitleOne(String unit, String day, int week) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Ciclo',
      'other': 'Semana',
    });
    return '$_temp0 $week: falta $day';
  }

  @override
  String skipLeftoverTitleMany(String unit, int week, int count) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Ciclo',
      'other': 'Semana',
    });
    return '$_temp0 $week: faltam $count dias';
  }

  @override
  String skipLeftoverBody(String unit, String days, int next) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'o ciclo',
      'other': 'a semana',
    });
    return 'Uma nova semana começou. Faça agora o que falta ($days) ou comece $_temp0 $next.';
  }

  @override
  String skipLeftoverBodyEnd(String days) {
    return 'Uma nova semana começou. Faça agora o que falta ($days) ou termine o programa aqui.';
  }

  @override
  String skipLeftoverDo(String day) {
    return 'Fazer $day';
  }

  @override
  String skipLeftoverStart(String unit, int week) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'ciclo',
      'other': 'semana',
    });
    return 'Começar $_temp0 $week';
  }

  @override
  String get skipLeftoverFinish => 'Terminar o programa';

  @override
  String get skipLeftoverLater => 'Mais tarde';

  @override
  String skipNoticeNext(String unit, String days, String day, int week) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Ciclo',
      'other': 'Semana',
    });
    return 'Pulado: $days. A seguir: $_temp0 $week · $day';
  }

  @override
  String skipNoticeEnd(String days) {
    return 'Pulado: $days. O programa terminou.';
  }

  @override
  String skipNoticeAutoNext(String unit, String days, String day, int week) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Ciclo',
      'other': 'Semana',
    });
    return 'Uma nova semana começou. Pulado: $days. A seguir: $_temp0 $week · $day';
  }

  @override
  String skipNoticeAutoEnd(String days) {
    return 'Uma nova semana começou. Pulado: $days. O programa terminou.';
  }

  @override
  String skipNoticeCarriedOn(String unit, String day, int week) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'O ciclo',
      'other': 'A semana',
    });
    return '$_temp0 $week continua com $day.';
  }

  @override
  String get skipButton => 'Pular';

  @override
  String skipSheetTitle(String day) {
    return 'Pular $day?';
  }

  @override
  String get skipThisDay => 'Pular este dia';

  @override
  String skipRestOfWeek(String unit, int week) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'do ciclo',
      'other': 'da semana',
    });
    return 'Pular o resto $_temp0 $week';
  }

  @override
  String skipNextIs(String unit, String day, int week) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Ciclo',
      'other': 'Semana',
    });
    return 'A seguir: $_temp0 $week · $day';
  }

  @override
  String get skipEndsProgram => 'Isso termina o programa';

  @override
  String get skipDoAnyway => 'Fazer mesmo assim';

  @override
  String get daySkipped => 'Pulado';

  @override
  String skipAnywayNotice(String day) {
    return 'De novo a seguir: $day.';
  }

  @override
  String skipWeekSkipped(int count) {
    return 'Pulados: $count';
  }

  @override
  String get settingsWeekLeftover =>
      'Quando uma semana termina com dias por fazer';

  @override
  String get settingsWeekLeftoverAsk => 'Perguntar';

  @override
  String get settingsWeekLeftoverAskHint =>
      'A tela Hoje pergunta se é para fazer os dias que faltam ou começar a próxima semana.';

  @override
  String get settingsWeekLeftoverCarryOn => 'Continuar';

  @override
  String get settingsWeekLeftoverCarryOnHint =>
      'Siga de onde você parou: os dias que faltam vêm primeiro, diga o calendário o que disser.';

  @override
  String get settingsWeekLeftoverNextWeek => 'Próxima semana';

  @override
  String get settingsWeekLeftoverNextWeekHint =>
      'Começa a próxima semana: os dias que faltam são pulados quando uma nova semana começa.';

  @override
  String coachProgramStarts(String name, String day) {
    return '$name · começa: $day';
  }

  @override
  String coachFeedSkipped(String name, int week, String day, String program) {
    return '$name pulou: Semana $week · $day de $program';
  }

  @override
  String cardioPlanZone(String amount, int zone) {
    return '$amount zona $zone';
  }

  @override
  String cardioPlanZones(String amount, int from, int to) {
    return '$amount zonas $from–$to';
  }

  @override
  String cardioBlocksDone(int done, int total) {
    return '$done de $total blocos';
  }

  @override
  String cardioBlocksShort(int done, int total) {
    return '$done/$total blocos';
  }

  @override
  String cardioRoundsDone(int done, int total) {
    return '$done de $total rodadas';
  }

  @override
  String cardioTimeOf(String done, String total) {
    return '$done de $total';
  }

  @override
  String get summaryIntervals => 'Intervalos';

  @override
  String get summaryBlocks => 'Blocos';

  @override
  String get summaryAvgHeart => 'Freq. cardíaca média';

  @override
  String get phaseNotRun => 'Não feito';

  @override
  String phaseEditTitle(String phase, String planned) {
    return '$phase · planejado $planned';
  }

  @override
  String get phaseHeartField => 'bpm';

  @override
  String get phaseSave => 'Salvar';

  @override
  String cardioBlockOf(int block, int blocks) {
    return 'Bloco $block de $blocks';
  }

  @override
  String get cardioEndSession => 'Encerrar sessão';

  @override
  String get cardioSkipSession => 'Pular sessão';

  @override
  String cardioIntervalsDone(int done, int total) {
    return 'Intervalos · $done de $total rodadas';
  }

  @override
  String get phaseClear => 'Limpar';

  @override
  String get settingsLanguage => 'Idioma';

  @override
  String get settingsLanguagePhone => 'Igual ao do celular';

  @override
  String get obLanguageTitle => 'Qual idioma você quer?';

  @override
  String get obLanguageHint => 'Você pode mudar depois no Perfil.';

  @override
  String get unitKg => 'kg';

  @override
  String get unitLb => 'lb';

  @override
  String get unitKm => 'km';

  @override
  String get unitMi => 'mi';

  @override
  String unitMeters(String count) {
    return '$count m';
  }

  @override
  String listAnd(String first, String last) {
    return '$first e $last';
  }

  @override
  String heartRateBelow(String bpm) {
    return '<$bpm bpm';
  }

  @override
  String heartRateFrom(String bpm) {
    return '$bpm+ bpm';
  }

  @override
  String get heartRateStrap => 'Cinta';

  @override
  String get bandYellow => 'Amarelo';

  @override
  String get bandOrange => 'Laranja';

  @override
  String get bandRed => 'Vermelho';

  @override
  String get bandPink => 'Rosa';

  @override
  String get bandPurple => 'Roxo';

  @override
  String get bandBlue => 'Azul';

  @override
  String get bandGreen => 'Verde';

  @override
  String get bandBrown => 'Marrom';

  @override
  String get bandBlack => 'Preto';

  @override
  String get bandGrey => 'Cinza';

  @override
  String get bandOther => 'Elástico';

  @override
  String get eqDumbbell => 'Halteres';

  @override
  String get eqAdjustableDumbbells => 'Halteres ajustáveis';

  @override
  String get eqDumbbellHandles => 'Hastes de halter montável';

  @override
  String get eqBarbell => 'Barra';

  @override
  String get eqEzBar => 'Barra W';

  @override
  String get eqTrapBar => 'Barra hexagonal';

  @override
  String get eqSafetySquatBar => 'Barra safety squat';

  @override
  String get eqFixedBarbells => 'Barras de peso fixo';

  @override
  String get eqWeightPlates => 'Anilhas';

  @override
  String get eqKettlebell => 'Kettlebells';

  @override
  String get eqMedicineBall => 'Medicine ball';

  @override
  String get eqSlamBall => 'Slam ball';

  @override
  String get eqSandbag => 'Sandbag';

  @override
  String get eqWeightVest => 'Colete de peso';

  @override
  String get eqDipBelt => 'Cinto para paralelas';

  @override
  String get eqAnkleWeights => 'Caneleiras';

  @override
  String get eqFlatBench => 'Banco reto';

  @override
  String get eqAdjustableBench => 'Banco regulável';

  @override
  String get eqInclineBench => 'Banco inclinado';

  @override
  String get eqDeclineBench => 'Banco declinado';

  @override
  String get eqBenchPressStation => 'Estação de supino';

  @override
  String get eqPreacherBench => 'Banco Scott';

  @override
  String get eqSquatRack => 'Rack de agachamento';

  @override
  String get eqPowerRack => 'Power rack';

  @override
  String get eqSmithMachine => 'Smith';

  @override
  String get eqPullUpBar => 'Barra fixa';

  @override
  String get eqDipStation => 'Barras paralelas';

  @override
  String get eqCaptainsChair => 'Paralela com apoio de costas';

  @override
  String get eqRomanChair => 'Banco romano';

  @override
  String get eqGluteHamDeveloper => 'Banco GHD';

  @override
  String get eqLandmine => 'Landmine';

  @override
  String get eqPlyoBox => 'Caixa de salto';

  @override
  String get eqStepPlatform => 'Step';

  @override
  String get eqDualCable => 'Polia dupla ajustável';

  @override
  String get eqCableCrossover => 'Crossover';

  @override
  String get eqSingleCable => 'Polia simples';

  @override
  String get eqLatPulldown => 'Puxador alto';

  @override
  String get eqSeatedCableRow => 'Remada baixa';

  @override
  String get eqRopeAttachment => 'Corda para polia';

  @override
  String get eqStraightBarAttachment => 'Barra reta para polia';

  @override
  String get eqVBarAttachment => 'Barra V para polia';

  @override
  String get eqLatBarAttachment => 'Barra de puxada';

  @override
  String get eqDHandles => 'Puxadores estribo';

  @override
  String get eqAnkleStrap => 'Tornozeleira para polia';

  @override
  String get eqLegPress => 'Leg press';

  @override
  String get eqHackSquat => 'Hack';

  @override
  String get eqPendulumSquat => 'Agachamento pêndulo';

  @override
  String get eqBeltSquat => 'Belt squat';

  @override
  String get eqLegExtension => 'Cadeira extensora';

  @override
  String get eqSeatedLegCurl => 'Cadeira flexora';

  @override
  String get eqLyingLegCurl => 'Mesa flexora';

  @override
  String get eqStandingLegCurl => 'Flexora em pé';

  @override
  String get eqHipAbductor => 'Cadeira abdutora';

  @override
  String get eqHipAdductor => 'Cadeira adutora';

  @override
  String get eqHipThrustMachine => 'Máquina de elevação pélvica';

  @override
  String get eqGluteKickback => 'Máquina de coice para glúteos';

  @override
  String get eqStandingCalfRaise => 'Panturrilha em pé';

  @override
  String get eqSeatedCalfRaise => 'Panturrilha sentado';

  @override
  String get eqChestPress => 'Supino máquina';

  @override
  String get eqInclineChestPress => 'Supino inclinado máquina';

  @override
  String get eqPecDeck => 'Voador / voador inverso';

  @override
  String get eqShoulderPress => 'Desenvolvimento máquina';

  @override
  String get eqLateralRaiseMachine => 'Elevação lateral máquina';

  @override
  String get eqRowMachine => 'Remada máquina com apoio no peito';

  @override
  String get eqTBarRow => 'Remada cavalinho';

  @override
  String get eqPulldownMachine => 'Puxada articulada';

  @override
  String get eqPulloverMachine => 'Pullover máquina';

  @override
  String get eqAssistedPullUp => 'Graviton (barra fixa / paralelas)';

  @override
  String get eqBicepCurlMachine => 'Rosca bíceps máquina';

  @override
  String get eqTricepsMachine => 'Tríceps / paralelas máquina';

  @override
  String get eqBackExtension => 'Extensão lombar máquina';

  @override
  String get eqReverseHyper => 'Reverse hyper';

  @override
  String get eqAbCrunchMachine => 'Abdominal máquina';

  @override
  String get eqRotaryTorso => 'Rotação de tronco';

  @override
  String get eqResistanceBands => 'Elásticos de resistência';

  @override
  String get eqLoopBands => 'Mini bands';

  @override
  String get eqPullUpBands => 'Elásticos para barra fixa';

  @override
  String get eqSuspensionTrainer => 'Fita de suspensão';

  @override
  String get eqRings => 'Argolas';

  @override
  String get eqTreadmill => 'Esteira';

  @override
  String get eqRowingMachine => 'Remo ergométrico';

  @override
  String get eqStationaryBike => 'Bicicleta ergométrica';

  @override
  String get eqRecumbentBike => 'Bicicleta horizontal';

  @override
  String get eqSpinBike => 'Bicicleta de spinning';

  @override
  String get eqAirBike => 'Air bike';

  @override
  String get eqElliptical => 'Elíptico';

  @override
  String get eqStairClimber => 'Escada';

  @override
  String get eqSkiErg => 'Ski erg';

  @override
  String get eqArmErgometer => 'Ergômetro de braço';

  @override
  String get eqJumpRope => 'Corda de pular';

  @override
  String get eqPool => 'Piscina';

  @override
  String get eqAbWheel => 'Roda abdominal';

  @override
  String get eqStabilityBall => 'Bola suíça';

  @override
  String get eqBosu => 'Bosu';

  @override
  String get eqFoamRoller => 'Rolo de liberação';

  @override
  String get eqExerciseMat => 'Colchonete';

  @override
  String get eqSled => 'Trenó';

  @override
  String get eqBattleRopes => 'Corda naval';

  @override
  String get eqClimbingRope => 'Corda de escalada';

  @override
  String get eqStretchingStrap => 'Fita de alongamento';

  @override
  String get eqParallettes => 'Paralletes';

  @override
  String get eqHandGripper => 'Hand grip';

  @override
  String get eqWristRoller => 'Rolo de punho';

  @override
  String get eqTire => 'Pneu';

  @override
  String get eqSledgehammer => 'Marreta';

  @override
  String get permCamera =>
      'Tirar fotos de progresso e fotos dos seus próprios exercícios. Elas ficam neste iPhone e nunca são enviadas.';

  @override
  String get permPhotos =>
      'Escolher fotos de progresso e fotos dos seus próprios exercícios. Elas ficam neste iPhone e nunca são enviadas.';

  @override
  String get permHealthRead =>
      'Ler seu peso corporal, gordura corporal e massa magra para mostrar a tendência (mantidos neste iPhone), importar treinos de outros apps com a frequência cardíaca deles e ler seu sono, frequência cardíaca, variabilidade da frequência cardíaca, frequência respiratória, oxigênio no sangue, temperatura do pulso, passos, energia ativa e VO2 máx. para dar uma nota ao seu sono e ao quanto você está recuperado. Se você entrar em uma conta, os treinos importados sincronizam com ela; dados de sono, coração e atividade, só se você ativar isso.';

  @override
  String get permHealthWrite =>
      'Salvar no Apple Health seus treinos finalizados, com o trajeto de uma atividade que você acompanhou com GPS, o peso corporal e a gordura corporal.';

  @override
  String get permLocation =>
      'Medir a distância e desenhar o trajeto de uma corrida, caminhada, pedal ou trilha que você escolher acompanhar com GPS. Sua localização é lida só enquanto essa sessão grava. O trajeto não é enviado ao nosso servidor; ele pode ser salvo no Apple Health.';

  @override
  String get permLocationAlways =>
      'O Sore Today nunca pede sua localização o tempo todo. Ele a lê só enquanto grava uma atividade que você escolheu acompanhar com GPS, inclusive com a tela bloqueada.';

  @override
  String get permBluetooth =>
      'Ler a frequência cardíaca da sua cinta peitoral ou braçadeira durante os treinos.';

  @override
  String get permWatchHealthRead =>
      'Mostrar sua frequência cardíaca durante um treino.';

  @override
  String get permWatchHealthWrite =>
      'Salvar no Apple Health seus treinos com frequência cardíaca, calorias, distância e trajetos.';

  @override
  String get permWatchLocation =>
      'Gravar o trajeto, a distância e o ritmo das suas corridas, pedais, trilhas e sessões de natação ao ar livre.';

  @override
  String get healthPrivacyTitle => 'Como o Sore Today usa os dados de saúde';

  @override
  String get healthPrivacyReads =>
      'Ele lê sono, frequência cardíaca, frequência cardíaca de repouso, variabilidade da frequência cardíaca, respiração, oxigênio no sangue, temperatura da pele, passos, energia ativa, VO2 máx., peso corporal, gordura corporal, massa magra e treinos de outros apps, para mostrar sua prontidão, recuperação, corpo e treino.';

  @override
  String get healthPrivacyWrites =>
      'Ele grava os treinos que você finaliza, com a distância e o trajeto, e o peso corporal e a gordura corporal que você registra.';

  @override
  String get healthPrivacyAccount =>
      'Sem uma conta, tudo isso fica neste celular. Com uma, os treinos de outros apps sincronizam junto com seus treinos, e os dados de sono, coração e atividade só se você ativar Sincronizar dados de saúde. Peso corporal, gordura corporal e massa magra lidos do Health Connect nunca saem deste celular.';

  @override
  String get healthPrivacyNever =>
      'Eles nunca são vendidos nem usados para publicidade.';

  @override
  String get healthPrivacyOpen => 'Ler a política de privacidade';

  @override
  String get healthPrivacyClose => 'Fechar';

  @override
  String get waWarmupsDone => 'Aquecimento feito';

  @override
  String get waSkipSet => 'Pular série';

  @override
  String get waAddSet => 'Adicionar série';

  @override
  String get waChangeExercise => 'Mudar exercício';

  @override
  String get waSkipExercise => 'Pular exercício';

  @override
  String get waCompleteExercise => 'Concluir exercício';

  @override
  String get waEffort => 'Esforço';

  @override
  String get waEndWorkout => 'Encerrar treino';

  @override
  String get waNotes => 'Notas';

  @override
  String get waMoreOnIphone => 'Mais no iPhone';

  @override
  String get waChange => 'Alterar';

  @override
  String get waRepsInReserve => 'Reps em reserva';

  @override
  String get waDone => 'Pronto';

  @override
  String get waSaved => 'Salvo';

  @override
  String waSavedKm(String km) {
    return 'Salvo · $km km';
  }

  @override
  String waStartingNow(String name) {
    return 'Começando: $name';
  }

  @override
  String waNextIn(String phase) {
    return '$phase em';
  }

  @override
  String get waAboveRange => 'Acima da faixa · alivie';

  @override
  String get waBelowRange => 'Abaixo da faixa · acelere';

  @override
  String waAboveZone(String zone) {
    return 'Acima da zona $zone · alivie';
  }

  @override
  String waBelowZone(String zone) {
    return 'Abaixo da zona $zone · acelere';
  }

  @override
  String get waGoalReached => 'Meta atingida · continue ou encerre';

  @override
  String get waPausedOnIphone => 'Pausado no iPhone';

  @override
  String get waResumed => 'Retomado';

  @override
  String get waPaused => 'Pausado';

  @override
  String waOf(String index, String count) {
    return '$index de $count';
  }

  @override
  String get waStillGoing => 'Ainda treinando?';

  @override
  String get waNothingLogged => 'Nada registrado há um tempo.';

  @override
  String get waIphoneUnreachable => 'iPhone fora de alcance.';

  @override
  String get waKeepGoing => 'Continuar';

  @override
  String get waStopOnWatch => 'Parar no relógio';

  @override
  String get waStopSavesNothing =>
      'Parar no relógio não salva nada no app Saúde.';

  @override
  String get waNotConnected => 'iPhone não conectado';

  @override
  String get waNotConnectedKept =>
      'iPhone não conectado. As séries ficam no relógio.';

  @override
  String waZone(String zone) {
    return 'Zona $zone';
  }

  @override
  String waZoneShort(String zone) {
    return 'Z$zone';
  }

  @override
  String get waInRange => 'Na faixa';

  @override
  String get waBelow => 'Abaixo · acelere';

  @override
  String get waAbove => 'Acima · alivie';

  @override
  String get waSuggestedSame => 'Sugerido · igual à última vez';

  @override
  String get waSuggestedOnly => 'Sugerido · sem última vez';

  @override
  String get waSuggested => 'Sugerido';

  @override
  String get waLastTime => 'Última vez';

  @override
  String get waEnteredOnPhone => 'Digitado no celular';

  @override
  String get waEnteredOther => 'Outro';

  @override
  String get waEnteredShowOthers =>
      'Digitado no celular. Mostrar sugerido e última vez';

  @override
  String get waUsePhone => 'Usar o que está no celular';

  @override
  String get waExercises => 'Exercícios';

  @override
  String waLast(String values) {
    return 'Última $values';
  }

  @override
  String get waElapsed => 'Decorrido';

  @override
  String get waVolume => 'Volume';

  @override
  String get waSets => 'Séries';

  @override
  String get waHeartRate => 'Freq. cardíaca';

  @override
  String waHeartRateFrom(String source) {
    return 'Freq. cardíaca · $source';
  }

  @override
  String get waBackToSet => 'Voltar à série';

  @override
  String get waReps => 'Reps';

  @override
  String get waWeight => 'Peso';

  @override
  String get waLoad => 'Carga';

  @override
  String get waStopAlert => 'Gire a Coroa ou toque para parar';

  @override
  String get waTimeInZone => 'Tempo na zona';

  @override
  String get waNextSegment => 'Próximo segmento';

  @override
  String get waLeft => 'Falta';

  @override
  String get waDistance => 'Distância';

  @override
  String get waPace => 'Ritmo';

  @override
  String get waAvgHeartRate => 'FC média';

  @override
  String get waTarget => 'Alvo';

  @override
  String get waPlan => 'Plano';

  @override
  String get waResume => 'Retomar';

  @override
  String get waPause => 'Pausar';

  @override
  String get waLockWater => 'Bloqueio de água';

  @override
  String get waZoneAlerts => 'Alertas de zona';

  @override
  String get waEnd => 'Encerrar';

  @override
  String get waSkip => 'Pular';

  @override
  String waNextIs(String name) {
    return 'Próximo: $name';
  }

  @override
  String get waNothingNext => 'Nada a seguir · última série feita';

  @override
  String get waStartingOnIphone => 'Começando no iPhone…';

  @override
  String get waWorkout => 'Treino';

  @override
  String get waOpenOnIphone => 'Abrir no iPhone';

  @override
  String get waFollow => 'Seguir no relógio';

  @override
  String get waStart => 'Começar';

  @override
  String get waIphoneAway => 'iPhone longe · sincroniza depois';

  @override
  String get waNeedsIphone => 'Precisa do iPhone';

  @override
  String get waNoProgramDay => 'Nenhum dia de programa para começar.';

  @override
  String get waStartOnIphone => 'Comece um treino no iPhone e ele abre aqui.';

  @override
  String get waOpenApp => 'Abra o Sore Today no iPhone.';

  @override
  String get waComesFromIphone => 'O treino vem do iPhone.';

  @override
  String get waNext => 'Próximo';

  @override
  String waSetCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count séries',
      one: '$count série',
    );
    return '$_temp0';
  }

  @override
  String waExerciseCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count exercícios',
      one: '$count exercício',
    );
    return '$_temp0';
  }

  @override
  String waSegmentCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count segmentos',
      one: '$count segmento',
    );
    return '$_temp0';
  }

  @override
  String get waTime => 'Tempo';

  @override
  String get waFinishWorkout => 'Finalizar treino';

  @override
  String get waDiscard => 'Descartar';

  @override
  String get waFinishOffline =>
      'iPhone não conectado: Finalizar salva no app Saúde aqui; o iPhone recebe quando o app dele abrir.';

  @override
  String get waDiscardQuestion => 'Descartar este treino?';

  @override
  String get waDiscardWorkout => 'Descartar treino';

  @override
  String get waKeepIt => 'Manter';

  @override
  String get waDiscardNote => 'Nada é salvo no app Saúde nem no iPhone.';

  @override
  String get waWhere => 'Onde';

  @override
  String get waPool => 'Piscina';

  @override
  String get waOpenWater => 'Águas abertas';

  @override
  String get waOutdoor => 'Ao ar livre';

  @override
  String get waIndoor => 'Coberto';

  @override
  String get waHowDidItFeel => 'Como foi?';

  @override
  String get waCardioDone => 'Cardio feito';

  @override
  String get waCardio => 'Cardio';

  @override
  String waMinutesShort(String count) {
    return '${count}m';
  }

  @override
  String get waPhaseWarmup => 'Aquecimento';

  @override
  String get waPhaseWork => 'Forte';

  @override
  String get waPhaseRest => 'Descanso';

  @override
  String get waPhaseCooldown => 'Desaquecimento';

  @override
  String get waPhaseSteady => 'Constante';

  @override
  String waWeek(String week) {
    return 'Semana $week';
  }

  @override
  String waSetNumber(String index, String count) {
    return 'Série $index/$count';
  }

  @override
  String waWarmupNumber(String index, String count) {
    return 'Aquec. $index/$count';
  }

  @override
  String waWarmupNumberShort(String index, String count) {
    return 'A$index/$count';
  }

  @override
  String get waBodyweight => 'PC';

  @override
  String get waTypeSet => 'Série';

  @override
  String get waTypeWarmup => 'Aquecimento';

  @override
  String get waTypeDrop => 'Drop set';

  @override
  String get waTypePartial => 'Parciais';

  @override
  String get waTypeHold => 'Isometria';

  @override
  String get waTypeMyoRep => 'Myo-rep';

  @override
  String get waTypeExtra => 'Série extra';

  @override
  String waSetOf(String kind, String index, String count) {
    return '$kind $index de $count';
  }

  @override
  String waBpm(String bpm) {
    return '$bpm bpm';
  }

  @override
  String waBpmUpTo(String bpm) {
    return 'Até $bpm bpm';
  }

  @override
  String waBpmFrom(String bpm) {
    return '$bpm bpm ou mais';
  }

  @override
  String get waTalkFull => 'Dá para falar frases inteiras';

  @override
  String get waTalkShort => 'Dá para falar frases curtas';

  @override
  String get waTalkFew => 'Só algumas palavras por vez';

  @override
  String get waTalkNone => 'Forte demais para falar';

  @override
  String waRound(String round, String rounds) {
    return 'Rodada $round de $rounds';
  }

  @override
  String get waToday => 'Hoje';

  @override
  String waTodayIs(String name) {
    return 'Hoje: $name';
  }

  @override
  String get waNothingPlanned => 'Nenhum treino planejado';

  @override
  String get waWidgetAbout =>
      'O treino de hoje, ou a série e o descanso do treino em andamento.';

  @override
  String waRestOver(String detail) {
    return 'Fim do descanso · $detail';
  }

  @override
  String get waNotUpdating => 'Sem atualizar · Abra o app';

  @override
  String get waSwapOriginal => 'O exercício do plano';

  @override
  String get waSwapPlanned => 'No plano';

  @override
  String get waSwapElsewhere => 'Outro equipamento';

  @override
  String get waSwapSameMuscle => 'Mesmo músculo';
}
