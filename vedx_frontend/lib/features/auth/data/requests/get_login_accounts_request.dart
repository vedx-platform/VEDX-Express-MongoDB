class GetLoginAccountsRequest {
  final String challengeToken;

  const GetLoginAccountsRequest({required this.challengeToken});

  Map<String, dynamic> toJson() {
    return {
      'challengeToken': challengeToken,
    };
  }
}
