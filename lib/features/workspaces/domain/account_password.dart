import 'dart:convert';

/// Why the server would refuse a new password.
enum PasswordProblem { tooShort, tooLong }

const minPasswordLength = 8;

/// bcrypt's limit, which the server enforces: accented letters take two
/// bytes and emoji four.
const maxPasswordBytes = 72;

PasswordProblem? passwordProblem(String password) {
  if (password.length < minPasswordLength) return PasswordProblem.tooShort;
  if (utf8.encode(password).length > maxPasswordBytes) {
    return PasswordProblem.tooLong;
  }
  return null;
}
