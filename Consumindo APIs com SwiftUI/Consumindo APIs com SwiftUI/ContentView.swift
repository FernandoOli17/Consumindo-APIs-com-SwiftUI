import SwiftUI


struct Pokemon: Codable {
    let name: String
    let id: Int
    let height: Int
    let weight: Int
    let sprites: Sprites
    let types: [TypeSlot]
    
    struct Sprites: Codable {
        let front_default: String?
    }
    
    struct TypeSlot: Codable {
        let type: TypeInfo
    }
    
    struct TypeInfo: Codable {
        let name: String
    }
}


class PokemonViewModel: ObservableObject {
    @Published var pokemon: Pokemon?
    @Published var carregando = false
    @Published var erro: String?
    @Published var entrada = ""
    
    
    func buscarPokemon() {
        
        guard !entrada.trimmingCharacters(in: .whitespaces).isEmpty else {
            self.erro = "Por favor, digite um nome ou ID!"
            return
        }
        
     
        self.erro = nil
        self.pokemon = nil
        self.carregando = true
        
  
        let urlString = "https://pokeapi.co/api/v2/pokemon/\(entrada.lowercased())"
        guard let url = URL(string: urlString) else {
            self.erro = "URL inválida"
            self.carregando = false
            return
        }
        
    
        URLSession.shared.dataTask(with: url) { data, response, error in
            DispatchQueue.main.async {
                self.carregando = false
                
                
                if let error = error {
                    self.erro = "Erro ao conectar: \(error.localizedDescription)"
                    return
                }
                
               
                guard let httpResponse = response as? HTTPURLResponse else {
                    self.erro = "Resposta inválida"
                    return
                }
                
              
                if httpResponse.statusCode == 404 {
                    self.erro = "Pokémon não encontrado. Tente outro nome ou ID."
                    return
                }
                
                
                if httpResponse.statusCode != 200 {
                    self.erro = "Erro do servidor: \(httpResponse.statusCode)"
                    return
                }
                
                
                guard let data = data else {
                    self.erro = "Nenhum dado recebido"
                    return
                }
                
                do {
                    let decoder = JSONDecoder()
                    let pokemonData = try decoder.decode(Pokemon.self, from: data)
                    self.pokemon = pokemonData
                } catch {
                    self.erro = "Erro ao processar dados: \(error.localizedDescription)"
                }
            }
        }.resume()
    }
    
    
    func formatarAltura(_ altura: Int) -> String {
        return "\((altura * 10)) cm"
    }
    
    
    func formatarPeso(_ peso: Int) -> String {
        let kg = Double(peso) / 10.0
        return String(format: "%.1f kg", kg)
    }
}


struct ContentView: View {
    @StateObject private var viewModel = PokemonViewModel()
    
    var body: some View {
        ZStack {
          
            LinearGradient(
                gradient: Gradient(colors: [Color(red: 1.0, green: 0.2, blue: 0.2), Color(red: 1.0, green: 0.8, blue: 0.0)]),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            VStack(spacing: 20) {
                
                Text("PokeAPI")
                    .font(.system(size: 36, weight: .bold))
                    .foregroundColor(.white)
                
                
                VStack(spacing: 12) {
                    
                    Text("Digite o nome do Pokémon:")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(.gray)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    
                    
                    HStack {
                        TextField("ex: pikachu ou 25", text: $viewModel.entrada)
                            .textFieldStyle(.roundedBorder)
                            .textInputAutocapitalization(.never)
                            .onSubmit {
                                viewModel.buscarPokemon()
                            }
                    }
                    
                   
                    Button(action: {
                        viewModel.buscarPokemon()
                    }) {
                        if viewModel.carregando {
                            HStack(spacing: 8) {
                                ProgressView()
                                    .tint(.white)
                                Text("Buscando...")
                            }
                        } else {
                            HStack(spacing: 8) {
                                Image(systemName: "magnifyingglass")
                                Text("Buscar Pokémon")
                            }
                        }
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .background(viewModel.carregando ? Color.gray : Color(red: 0.9, green: 0.1, blue: 0.1))
                    .foregroundColor(.white)
                    .fontWeight(.bold)
                    .cornerRadius(8)
                    .disabled(viewModel.carregando)
                }
                .padding(16)
                .background(Color.white)
                .cornerRadius(12)
                
              
                if let erro = viewModel.erro {
                    HStack(spacing: 12) {
                        Image(systemName: "exclamationmark.circle.fill")
                            .foregroundColor(.red)
                        Text(erro)
                            .font(.system(size: 14))
                            .foregroundColor(.red)
                        Spacer()
                    }
                    .padding(12)
                    .background(Color(red: 1.0, green: 0.9, blue: 0.9))
                    .cornerRadius(8)
                }
                
             
                if let pokemon = viewModel.pokemon {
                    ScrollView {
                        VStack(spacing: 16) {
                            
                            if let imageUrl = pokemon.sprites.front_default,
                               let url = URL(string: imageUrl) {
                                AsyncImage(url: url) { image in
                                    image
                                        .resizable()
                                        .scaledToFit()
                                        .frame(height: 150)
                                } placeholder: {
                                    ProgressView()
                                        .frame(height: 150)
                                }
                            } else {
                                Text("Sem imagem")
                                    .foregroundColor(.gray)
                                    .frame(height: 150)
                            }
                            
                           
                            VStack(alignment: .leading, spacing: 4) {
                                Text("Nome")
                                    .font(.caption)
                                    .foregroundColor(.gray)
                                Text(pokemon.name.uppercased())
                                    .font(.title2)
                                    .fontWeight(.bold)
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                            
                            
                            HStack(spacing: 12) {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text("ID")
                                        .font(.caption)
                                        .foregroundColor(.gray)
                                    Text("#\(pokemon.id)")
                                        .font(.system(size: 18, weight: .bold))
                                }
                                
                                VStack(alignment: .leading, spacing: 4) {
                                    Text("Tipos")
                                        .font(.caption)
                                        .foregroundColor(.gray)
                                    HStack(spacing: 6) {
                                        ForEach(pokemon.types, id: \.type.name) { slot in
                                            Text(slot.type.name.uppercased())
                                                .font(.caption)
                                                .padding(.horizontal, 8)
                                                .padding(.vertical, 4)
                                                .background(Color.purple)
                                                .foregroundColor(.white)
                                                .cornerRadius(12)
                                        }
                                    }
                                }
                                Spacer()
                            }
                            
                       
                            HStack(spacing: 12) {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text("Altura")
                                        .font(.caption)
                                        .foregroundColor(.gray)
                                    Text(viewModel.formatarAltura(pokemon.height))
                                        .font(.system(size: 18, weight: .bold))
                                }
                                
                                Spacer()
                                
                                VStack(alignment: .leading, spacing: 4) {
                                    Text("Peso")
                                        .font(.caption)
                                        .foregroundColor(.gray)
                                    Text(viewModel.formatarPeso(pokemon.weight))
                                        .font(.system(size: 18, weight: .bold))
                                }
                            }
                        }
                        .padding(16)
                        .background(Color(red: 0.9, green: 0.95, blue: 1.0))
                        .cornerRadius(12)
                    }
                }
                
                Spacer()
            }
            .padding(16)
        }
    }
}


