import 'package:flutter/material.dart'; // Importa os componentes visuais padrão do Google (Material Design)
import '../server/service_localizacao.dart'; // Conecta esta tela com o arquivo de lógica que faz a busca na API

class BuscaLocalizacaoPage extends StatefulWidget {
  const BuscaLocalizacaoPage({super.key});

  @override
  State<BuscaLocalizacaoPage> createState() => _BuscaLocalizacaoPageState();
}

class _BuscaLocalizacaoPageState extends State<BuscaLocalizacaoPage> {
  // ===========================================================================
  // BLOCO 1: VARIÁVEIS E CONFIGURAÇÕES INICIAIS
  // ===========================================================================
  
  // O controlador serve para capturar o texto de dentro do campo de digitação
  final _controller = TextEditingController(); 
  
  // Guarda o IP que o usuário digitou (começa nulo até o primeiro clique)
  String? campoIp; 
  
  // Ativa e instancia a nossa classe de serviço para podermos chamar a função de busca
  final apiService = LocalizacaoService(); 

  // ===========================================================================
  // BLOCO 2: FUNÇÃO AUXILIAR DE DESIGN (CONSTRUTOR DE CARDS)
  // ===========================================================================
  // Esta função evita que a gente tenha que repetir dezenas de linhas de código
  // para criar cada caixinha cinza. Ela recebe o ícone, o título e o valor e monta o Card.
  Widget _buildMapCard(IconData icon, String label, String value) {
    return Card(
      color: Colors.grey[900], // Define a cor de fundo do cartão como um cinza grafite bem escuro
      margin: const EdgeInsets.symmetric(vertical: 6.0), // Dá um pequeno espaçamento entre um card e outro
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)), // Deixa as bordas arredondadas
      child: ListTile(
        // leading define o que fica no início da linha (extrema esquerda) -> Inserimos o ícone em ciano
        leading: Icon(icon, color: Colors.cyanAccent, size: 28), 
        
        // title é o título superior do card -> Texto menor com opacidade (branco 60%)
        title: Text(
          label,
          style: const TextStyle(color: Colors.white60, fontSize: 12, fontWeight: FontWeight.bold),
        ),
        
        // subtitle fica logo abaixo do título -> Texto grande e branco com o dado real (ex: "San José")
        subtitle: Text(
          value,
          style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w500),
        ),
      ),
    );
  }

  // ===========================================================================
  // BLOCO 3: ESTRUTURA E DESENHO PRINCIPAL DA TELA (BUILD)
  // ===========================================================================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black, // Deixa o fundo principal do aplicativo todo preto
      appBar: AppBar(
        backgroundColor: Colors.black, // Deixa a barra superior preta combinando com o fundo
        elevation: 0, // Remove a linha de sombra da barra superior
        title: const Text(
          "RASTREAMENTO POR IP", 
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, letterSpacing: 1.5)
        ),
        centerTitle: true, // Centraliza o texto do título perfeitamente
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0), // Adiciona uma margem interna de 20 pixels nas bordas da tela
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch, // Obriga o campo e o botão a esticarem na largura máxima
          children: <Widget>[
            
            // 📝 SUB-BLOCO A: CAMPO DE TEXTO (INPUT)
            TextField(
              controller: _controller, // Vincula o campo ao nosso controlador lá do Bloco 1
              decoration: InputDecoration(
                labelText: "Digite o IP (ex: 8.8.8.8) ou deixe em branco para o seu",
                labelStyle: const TextStyle(color: Colors.white70),
                prefixIcon: const Icon(Icons.language, color: Colors.white70), // Adiciona o ícone de globo no início
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)), // Deixa as bordas do campo arredondadas
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                  borderSide: const BorderSide(color: Colors.white38), // Borda cinza quando o campo está ocioso
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                  borderSide: const BorderSide(color: Colors.cyanAccent, width: 2), // Borda ciano brilhante ao clicar
                ),
              ),
              style: const TextStyle(color: Colors.white, fontSize: 18),
              onSubmitted: (value) {
                // Executa a busca se o usuário apertar "Enter" no teclado do computador/celular
                setState(() {
                  campoIp = value; 
                });
              },
            ),
            const SizedBox(height: 15), // Espaçamento fixo entre o campo de texto e o botão
            
            // 🎯 SUB-BLOCO B: BOTÃO DE BUSCA
            ElevatedButton.icon(
              onPressed: () {
                // Dispara a busca quando o usuário clica fisicamente no botão branco
                setState(() {
                  campoIp = _controller.text; // Coleta o texto do controlador e salva na variável campoIp
                });
              },
              icon: const Icon(Icons.my_location, color: Colors.black), // Ícone de alvo de localização preto
              label: const Text("RASTREAR IP", style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white, // Botão branco sólido para dar alto contraste na tela preta
                padding: const EdgeInsets.symmetric(vertical: 15), // Aumenta a altura do botão para ficar mais elegante
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)), // Bordas arredondadas em 15
              ),
            ),
            const SizedBox(height: 25), // Espaçamento entre os controles de busca e os resultados embaixo
            
            // 🔄 SUB-BLOCO C: MONITOR DO FUTURO (FUTUREBUILDER)
            // Esta é a estrutura mais importante: ela fica escutando a API e decide o que mostrar na tela
            Expanded(
              child: FutureBuilder(
                future: apiService.buscarLocalizacao(campoIp), // Passa a função que busca os dados na internet
                builder: (context, snapshot) {
                  
                  // O switch analisa qual é o estado atual da conexão com a internet
                  switch (snapshot.connectionState) {
                    
                    // Se o aplicativo ainda não disparou nenhuma busca (estado inicial)
                    case ConnectionState.waiting:
                    case ConnectionState.none:
                      if (campoIp == null) {
                        return const Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.location_searching, color: Colors.white24, size: 64), // Ícone discreto apagado
                              SizedBox(height: 10),
                              Text("Aguardando comando de rastreio...", style: TextStyle(color: Colors.white38, fontSize: 16)),
                            ],
                          ),
                        );
                      }
                      
                      // Se o app já tem um IP mas a conexão está carregando, mostra a rodinha girando
                      return const Center(
                        child: CircularProgressIndicator(
                          valueColor: AlwaysStoppedAnimation<Color>(Colors.white), // Rodinha branca
                          strokeWidth: 4.0,
                        ),
                      );
                    
                    // Quando a busca termina, passamos para a verificação de sucesso ou erro
                    default:
                      // Se a API falhou ou o IP não existe, exibe a mensagem de erro em vermelho
                      if (snapshot.hasError) {
                        return const Center(
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.error_outline, color: Colors.redAccent),
                              SizedBox(width: 8),
                              Text('IP inválido ou erro de conexão.', style: TextStyle(color: Colors.redAccent, fontSize: 16)),
                            ],
                          ),
                        );
                      } else {
                        // Se deu tudo certo, pula para o Bloco 4 para renderizar os dados recebidos
                        return exibeResultado(context, snapshot); 
                      }
                  }
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ===========================================================================
  // BLOCO 4: PROCESSAMENTO E MAPEAMENTO DOS RESULTADOS DA API
  // ===========================================================================
  // Esta função é chamada apenas quando o FutureBuilder recebe os dados com sucesso.
  Widget exibeResultado(BuildContext context, AsyncSnapshot snapshot) {
    final dados = snapshot.data; // Armazena a resposta em formato JSON/Map que veio lá do servidor da API

    return ListView(
      physics: const BouncingScrollPhysics(), // Cria o efeito "elástico" ao rolar a lista (estilo iOS)
      children: [
        // Chamamos a função auxiliar do Bloco 2 para construir cada linha mapeando a chave exata do JSON
        _buildMapCard(Icons.flag, "PAÍS", dados["country"] ?? "-"),
        
        // Exibe o Nome do Estado juntamente com a sua Sigla entre parênteses
        _buildMapCard(Icons.map, "ESTADO (UF)", "${dados["regionName"]} (${dados["region"]})"),
        _buildMapCard(Icons.location_city, "CIDADE", dados["city"] ?? "-"),
        
        // Junta as chaves "lat" e "lon" para criar uma linha única de coordenadas geográficas
        _buildMapCard(Icons.pin_drop, "LATITUDE / LONGITUDE", "${dados["lat"]} / ${dados["lon"]}"),
        
        // Exibe o nome do Provedor de Internet (ex: "Facebook, Inc." ou "Copel")
        _buildMapCard(Icons.dns, "PROVEDOR DE INTERNET", dados["isp"] ?? "-"),
      ],
    );
  }
}