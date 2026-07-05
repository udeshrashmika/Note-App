class ApiEndpoints {
  static const String baseUrl =
      "https://notes-backend-1018160748972.asia-south1.run.app";

  static const String login = "/auth/login";

  static const String notes = "/notes";

  static String noteById(String id) => "/notes/$id";

  static const String health = "/health";
}
