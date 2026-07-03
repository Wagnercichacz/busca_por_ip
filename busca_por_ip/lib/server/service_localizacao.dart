import 'package:http/http.dart' as http; // Importa o pacote para fazer requisições na internet
import 'dart:convert'; // Conversor para transformar o texto que vem da internet em dados legíveis
import 'dart:io'; // Captura erros caso o computador fique sem internet

class LocalizacaoService {
  // Função que vai até a internet buscar a localização do IP digitado
  Future<Map<String, dynamic>> buscarLocalizacao(String? ip) async {
    // Se o usuário não digitar nada, mandamos o texto vazio (a API localiza o IP atual da máquina)
    final ipTratado = ip ?? "";

    try {
      // URL oficial da API ip-api pedindo a resposta em português (lang=pt-BR)
      final uri = Uri.parse("http://ip-api.com/json/$ipTratado?lang=pt-BR");
      
      // Faz a busca na internet e aguarda o servidor responder
      final response = await http.get(uri);
      
      // Código 200 significa sucesso na comunicação
      if (response.statusCode == 200) {
        final Map<String, dynamic> dados = json.decode(response.body);
        
        // Se a API retornar "fail", significa que o IP digitado é inválido ou não existe
        if (dados['status'] == 'fail') {
          throw Exception('IP inválido ou não encontrado.');
        }
        
        return dados; // Devolve o mapa com a cidade, país, etc.
      } else {
        throw Exception('Erro ao conectar com o servidor de mapas.');
      }
    } on SocketException {
      throw Exception('Sem conexão com a internet.');
    } catch (e) {
      rethrow;
    }
  }
}