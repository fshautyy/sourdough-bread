enum StarterStatus {
  active,
  readyToBake,
  movedToFridge;

  static StarterStatus fromName(String? name) => StarterStatus.values.firstWhere(
        (status) => status.name == name,
        orElse: () => StarterStatus.active,
      );
}
