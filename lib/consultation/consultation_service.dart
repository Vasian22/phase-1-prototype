import 'package:jitsi_meet_flutter_sdk/jitsi_meet_flutter_sdk.dart';
import '../models/consultation_model.dart';

class ConsultationService {
  // Singleton instance
  static final ConsultationService _instance = ConsultationService._internal();
  factory ConsultationService() => _instance;

  final JitsiMeet _jitsiMeet = JitsiMeet();
  final List<ConsultationModel> _mockConsultations = [];

  ConsultationService._internal() {
    initialize();
  }

  /// Initialize Jitsi SDK configs.
  void initialize() {
    // Currently, no explicit initialization is required by the SDK.
    // This method remains here to accommodate global initialization or event listners in the future.
  }

  /// Join a Jitsi Meet video consultation room.
  /// Configures audio enabled, video enabled, and disables the unsafe room warning.
  Future<void> joinMeeting({
    required String roomId,
    required String userName,
  }) async {
    final options = JitsiMeetConferenceOptions(
      room: roomId,
      configOverrides: {
        "startWithAudioMuted": false,
        "startWithVideoMuted": false,
        "enableInsecureRoomNameWarning": false,
      },
      featureFlags: {
        "unsaferoomwarning.enabled": false,
      },
      userInfo: JitsiMeetUserInfo(
        displayName: userName,
      ),
    );
    await _jitsiMeet.join(options);
  }

  // Scalable Firestore mock operations

  Future<ConsultationModel> createConsultation({
    required String doctorId,
    required String patientId,
    required String appointmentId,
  }) async {
    final roomId = "${doctorId}_${patientId}_$appointmentId";
    final consultation = ConsultationModel(
      roomId: roomId,
      doctorId: doctorId,
      patientId: patientId,
      appointmentId: appointmentId,
      status: 'active',
    );
    _mockConsultations.add(consultation);
    return consultation;
  }

  Future<ConsultationModel?> getConsultationByRoomId(String roomId) async {
    try {
      return _mockConsultations.firstWhere((c) => c.roomId == roomId);
    } catch (_) {
      return null;
    }
  }

  Future<ConsultationModel?> getConsultationForAppointment(String appointmentId) async {
    try {
      return _mockConsultations.firstWhere((c) => c.appointmentId == appointmentId);
    } catch (_) {
      return null;
    }
  }
}
