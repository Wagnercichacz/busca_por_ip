import 'package:flutter/material.dart';
import 'views/busca_localizacao_page.dart'; // Importa a nova página de localização

void main() {
  runApp(const MaterialApp(
    home: BuscaLocalizacaoPage(), // Define a tela de Rastreamento por IP como a inicial
    debugShowCheckedModeBanner: false, // Tira a barra vermelha de debug
  ));
}