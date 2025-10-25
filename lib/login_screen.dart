import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'shared/firebase_authentication.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  String _message = '';
  bool _isLogin = true;
  late FirebaseAuthentication auth;

  final TextEditingController txtUserName = TextEditingController();
  final TextEditingController txtPassword = TextEditingController();

  @override
  void initState() {
    super.initState();
    Firebase.initializeApp().whenComplete(() {
      auth = FirebaseAuthentication();
      setState(() {});
    });
  }

  // Champ UserName
  Widget userInput() {
    return Padding(
      padding: const EdgeInsets.only(top: 24),
      child: TextFormField(
        controller: txtUserName,
        keyboardType: TextInputType.emailAddress,
        decoration: const InputDecoration(
          hintText: 'User Name',
          icon: Icon(Icons.verified_user),
        ),
        validator: (text) => text!.isEmpty ? 'User Name is required' : '',
      ),
    );
  }

  // Champ Password
  Widget passwordInput() {
    return Padding(
      padding: const EdgeInsets.only(top: 24),
      child: TextFormField(
        controller: txtPassword,
        keyboardType: TextInputType.emailAddress,
        obscureText: true,
        decoration: const InputDecoration(
          hintText: 'Password',
          icon: Icon(Icons.enhanced_encryption),
        ),
        validator: (text) => text!.isEmpty ? 'Password is required' : '',
      ),
    );
  }

  // Bouton principal : Login / Sign Up
  Widget btnMain() {
    String btnText = _isLogin ? 'Log In' : 'Sign Up';
    return Padding(
      padding: const EdgeInsets.only(top: 128),
      child: SizedBox(
        height: 60,
        child: ElevatedButton(
          style: ButtonStyle(
            backgroundColor:
                MaterialStateProperty.all(Theme.of(context).primaryColorLight),
            shape: MaterialStateProperty.all<RoundedRectangleBorder>(
              RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24.0),
                side: const BorderSide(color: Colors.red),
              ),
            ),
          ),
          child: Text(
            btnText,
            style: TextStyle(
              fontSize: 18,
              color: Theme.of(context).primaryColorDark,
            ),
          ),
          onPressed: () {
            String userId = '';
            if (_isLogin) {
              auth.login(txtUserName.text, txtPassword.text).then((value) {
                if (value == null) {
                  setState(() {
                    _message = 'Login Error';
                  });
                } else {
                  userId = value;
                  setState(() {
                    _message = 'User $userId successfully logged in';
                  });
                }
              });
            } else {
              auth.createUser(txtUserName.text, txtPassword.text).then((value) {
                if (value == null) {
                  setState(() {
                    _message = 'Registration Error';
                  });
                } else {
                  userId = value;
                  setState(() {
                    _message = 'User $userId successfully signed in';
                  });
                }
              });
            }
          },
        ),
      ),
    );
  }

  // Bouton secondaire : changer entre Login / Sign Up
  Widget btnSecondary() {
    String buttonText = _isLogin ? 'Sign up' : 'Log In';
    return TextButton(
      child: Text(buttonText),
      onPressed: () {
        setState(() {
          _isLogin = !_isLogin;
        });
      },
    );
  }

  // Message de validation
  Widget txtMessage() {
    return Text(
      _message,
      style: TextStyle(
        fontSize: 16,
        color: Theme.of(context).primaryColorDark,
        fontWeight: FontWeight.bold,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Login Screen'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () {
              auth.logout().then((value) {
                if (value) {
                  setState(() {
                    _message = 'User Logged Out';
                  });
                } else {
                  setState(() {
                    _message = 'Unable to Log Out';
                  });
                }
              });
            },
          ),
        ],
      ),
      body: Container(
        padding: const EdgeInsets.all(36),
        child: ListView(
          children: [
            userInput(),
            passwordInput(),
            btnMain(),
            btnSecondary(),
            txtMessage(),
          ],
        ),
      ),
    );
  }
}
