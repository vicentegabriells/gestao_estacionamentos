# 🅿️ Plataforma Inteligente de Gestão de Estacionamentos (PIGE)

## 📝 Sobre o Projeto

O **PIGE** é um aplicativo mobile construído em **Flutter** e **Firebase** que visa modernizar a experiência de gerenciamento e uso de estacionamentos.\
Estudantes: **Larissa Borges Nascimento de Oliveira**, **Thiago Santana Santos** e **Vicente Gabriel Loiola Souza**. *IFS-Campus Lagarto*.

- OBS.: Projeto ainda em andamento.

### O Aplicativo

O aplicativo oferece duas interfaces principais:

1.  **Motorista (Usuário):** Permite buscar estacionamentos próximos via Google Maps, visualizar vagas disponíveis em tempo real, fazer agendamentos futuros, cancelar, editar e pagar digitalmente (Checkout/Simulação de Pagamento) por Pix ou Cartão.
2.  **Administrador (Gestor):** Oferece um painel para monitorar e gerenciar seus estacionamentos, alterando status de vagas e acompanhando o faturamento em tempo real (Painel Operacional).

---

## 🛠️ Pré-requisitos e Instalação

Para rodar este projeto em sua máquina local, você precisará ter o ambiente de desenvolvimento configurado corretamente.

### 1. Ferramentas Necessárias

* **Flutter SDK (Versão 3.x ou superior):** Framework principal de desenvolvimento.
* **IDE (VS Code ou Android Studio):** Recomendamos o VS Code com a extensão Dart e Flutter.
* **Firebase CLI (Command Line Interface):** Necessário para gerenciar o projeto Firebase e a configuração local.
* **API de mapa**: preferencialmente o Google Maps.

### 2. Instalação de Dependências

Após clonar o repositório, navegue até a pasta raiz do projeto no terminal e execute o comando para instalar todas as dependências do Dart:

```bash```

flutter pub get

### 3. ⚙️ Configuração do Firebase e Google Maps

O projeto depende de serviços em nuvem do Google e do Google Maps para o funcionamento do mapa e da persistência de dados.

## A. Configuração do Firebase

1. Crie um novo projeto no Console do Firebase.
2. Conecte o Flutter ao Firebase, seguindo os passos de inicialização para Android e Web: flutter configure
3. No console do Firebase, ative os seguintes serviços:
* Authentication: Habilite o login por Email/Senha.
* Firestore Database: Crie as coleções usuarios, estacionamentos, vagas (subcoleção) e reservas.

## B. Configuração das Chaves de API do Google Maps
O aplicativo usa o Google Maps tanto para o Front-end Web quanto para o Android.

1. Obtenha uma chave de API no Google Cloud Console.
2. Para Web: No arquivo ```web/index.html```, adicione sua chave na tag ```<script>``` do Google Maps.
3. Para Android: No arquivo ```android/app/src/main/AndroidManifest.xml```, adicione sua chave na tag ```<application>```.

### 4. ▶️ Executando o Projeto

Após todas as configurações e a inserção da chave do Google Maps, você pode rodar o projeto:

#### No Navegador (Web - Chrome/Edge):
1. No terminal, execute o comando para rodar no modo Web:
   ```bash
   flutter run -d chrome
   ```
   Ou, se preferir o modo wasm:
   ```bash
   flutter run -d web --wasm
   ```
2. O aplicativo será aberto automaticamente no navegador Chrome.
3. Certifique-se de que o dispositivo de destino no VS Code/flutter seja definido como "Chrome".

#### Em Emulador/Dispotivo Android:
1. Tenha um emulador Android aberto ou um dispositivo físico conectado via USB.
2. Execute o comando no terminal:
   ```bash
   flutter run
   ```
   ou selecione o dispositivo no dropdown do VS Code antes de rodar.

#### Em Dispositivo iOS:
1. Necessário um Mac com Xcode instalado.
2. Execute `flutter run` em um dispositivo iOS ou simulador.

### 5. 📱 Dispositivos Suportados

- **Web:** Chrome, Edge, Firefox, Safari (compatível com Flutter Web)
- **Android:** Dispositivos com Android 7.0+ (API 24+)
- **iOS:** Dispositivos com iOS 12.0+ (requiere Mac para build nativo)
