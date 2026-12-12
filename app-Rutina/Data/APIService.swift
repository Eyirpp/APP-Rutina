
import Foundation

// MARK: - DATOS DE AUTENTICACIÓN

struct AuthRequest: Encodable {
    let email: String
    let password: String
}

struct AuthResponse: Decodable {
    let token: String
    let tokenType: String
    let userId: String
    let email: String
}


// MARK: - MODELO DE RETO RECIBIDO DESDE LA API

struct APIChallenge: Identifiable {

    let apiRecordID: String
    let retoID: Int
    let titulo: String
    let descripcion: String
    let categoria: String
    let puntos: Int

    var id: String {
        apiRecordID
    }
}

private struct APIChallengePayload: Decodable {
    let tipo: String
    let retoId: Int
    let titulo: String
    let descripcion: String
    let categoria: String
    let puntos: Int
}


// MARK: - ERRORES DE API

enum APIError: LocalizedError {

    case invalidURL
    case invalidResponse
    case serverError(Int)
    case missingToken

    var errorDescription: String? {

        switch self {

        case .invalidURL:
            return "La dirección de la API no es válida."

        case .invalidResponse:
            return "No se recibió una respuesta válida."

        case .serverError(let status):
            return "Error del servidor. Código: \(status)"

        case .missingToken:
            return "No se encontró el token. Inicia sesión nuevamente."
        }
    }
}


// MARK: - SERVICIO DE CONEXIÓN

class APIService {

    static let shared = APIService()

    private let baseURL = "https://evolucionistadev.com/api"

    private init() {}


    // MARK: - 1. REGISTRO (POST /auth/register)

    func register(
        email: String,
        password: String
    ) async throws -> AuthResponse {

        return try await authenticate(
            endpoint: "/auth/register",
            email: email,
            password: password
        )
    }


    // MARK: - 2. INICIO DE SESIÓN (POST /auth/login)

    func login(
        email: String,
        password: String
    ) async throws -> AuthResponse {

        return try await authenticate(
            endpoint: "/auth/login",
            email: email,
            password: password
        )
    }


    // MARK: - 3. AUTENTICACIÓN

    private func authenticate(
        endpoint: String,
        email: String,
        password: String
    ) async throws -> AuthResponse {

        guard let url = URL(string: baseURL + endpoint) else {
            throw APIError.invalidURL
        }

        var request = URLRequest(url: url)

        request.httpMethod = "POST"

        request.setValue(
            "application/json",
            forHTTPHeaderField: "Content-Type"
        )

        request.setValue(
            "application/json",
            forHTTPHeaderField: "Accept"
        )

        let datos = AuthRequest(
            email: email,
            password: password
        )

        request.httpBody = try JSONEncoder().encode(datos)

        let (data, response) = try await URLSession.shared.data(
            for: request
        )

        guard let httpResponse = response as? HTTPURLResponse else {
            throw APIError.invalidResponse
        }

        guard (200...299).contains(httpResponse.statusCode) else {

            print("ERROR API:", httpResponse.statusCode)

            print(String(data: data, encoding: .utf8) ?? "")

            throw APIError.serverError(httpResponse.statusCode)
        }

        let respuesta = try JSONDecoder().decode(
            AuthResponse.self,
            from: data
        )

        // Guardar el token recibido para las solicitudes protegidas.
        UserDefaults.standard.set(
            respuesta.token,
            forKey: "authToken"
        )

        // Guardar el identificador del usuario.
        UserDefaults.standard.set(
            respuesta.userId,
            forKey: "userId"
        )

        print("AUTENTICACIÓN EXITOSA:", respuesta.email)

        return respuesta
    }


    // MARK: - 4. CONSULTAR RETOS (GET /data)

    func obtenerRetos() async throws -> [APIChallenge] {

        guard let url = URL(string: baseURL + "/data") else {
            throw APIError.invalidURL
        }

        guard let token = UserDefaults.standard.string(
            forKey: "authToken"
        ), !token.isEmpty else {
            throw APIError.missingToken
        }

        var request = URLRequest(url: url)

        request.httpMethod = "GET"

        request.setValue(
            "application/json",
            forHTTPHeaderField: "Accept"
        )

        request.setValue(
            "Bearer \(token)",
            forHTTPHeaderField: "Authorization"
        )

        let (data, response) = try await URLSession.shared.data(
            for: request
        )

        guard let httpResponse = response as? HTTPURLResponse else {
            throw APIError.invalidResponse
        }

        print("CÓDIGO GET DATA:", httpResponse.statusCode)

        guard (200...299).contains(httpResponse.statusCode) else {

            print(
                "RESPUESTA GET:",
                String(data: data, encoding: .utf8) ?? ""
            )

            throw APIError.serverError(httpResponse.statusCode)
        }

        guard let registros = try JSONSerialization.jsonObject(
            with: data
        ) as? [[String: Any]] else {
            throw APIError.invalidResponse
        }

        var retosAPI: [APIChallenge] = []

        for registro in registros {

            guard
                let apiRecordID = registro["id"] as? String,
                let payload = registro["payload"] as? [String: Any],
                let tipo = payload["tipo"] as? String,
                tipo == "reto"
            else {
                continue
            }

            do {

                let datosPayload = try JSONSerialization.data(
                    withJSONObject: payload
                )

                let reto = try JSONDecoder().decode(
                    APIChallengePayload.self,
                    from: datosPayload
                )

                let nuevoReto = APIChallenge(
                    apiRecordID: apiRecordID,
                    retoID: reto.retoId,
                    titulo: reto.titulo,
                    descripcion: reto.descripcion,
                    categoria: reto.categoria,
                    puntos: reto.puntos
                )

                retosAPI.append(nuevoReto)

            } catch {

                print("Error al interpretar un reto:", error)
            }
        }

        print("RETOS RECIBIDOS DESDE API:", retosAPI.count)

        return retosAPI.sorted {
            $0.retoID < $1.retoID
        }
    }


    // MARK: - 5. CREAR DATOS (POST /data)

    func guardarDatos(
        payload: [String: Any]
    ) async throws {

        guard let url = URL(string: baseURL + "/data") else {
            throw APIError.invalidURL
        }

        guard let token = UserDefaults.standard.string(
            forKey: "authToken"
        ), !token.isEmpty else {
            throw APIError.missingToken
        }

        var request = URLRequest(url: url)

        request.httpMethod = "POST"

        request.setValue(
            "application/json",
            forHTTPHeaderField: "Content-Type"
        )

        request.setValue(
            "application/json",
            forHTTPHeaderField: "Accept"
        )

        request.setValue(
            "Bearer \(token)",
            forHTTPHeaderField: "Authorization"
        )

        request.httpBody = try JSONSerialization.data(
            withJSONObject: payload
        )

        print("CREANDO REGISTRO EN LA API:")
        print(payload)

        let (data, response) = try await URLSession.shared.data(
            for: request
        )

        guard let httpResponse = response as? HTTPURLResponse else {
            throw APIError.invalidResponse
        }

        print("CÓDIGO POST DATA:", httpResponse.statusCode)

        print(
            "RESPUESTA POST:",
            String(data: data, encoding: .utf8) ?? "Sin respuesta"
        )

        guard (200...299).contains(httpResponse.statusCode) else {
            throw APIError.serverError(httpResponse.statusCode)
        }

        print("REGISTRO CREADO CORRECTAMENTE")
    }


    // MARK: - 6. ACTUALIZAR DATOS (PUT /data/{id})

    func actualizarDatos(
        apiRecordID: String,
        payload: [String: Any]
    ) async throws {

        guard let url = URL(
            string: baseURL + "/data/" + apiRecordID
        ) else {
            throw APIError.invalidURL
        }

        guard let token = UserDefaults.standard.string(
            forKey: "authToken"
        ), !token.isEmpty else {
            throw APIError.missingToken
        }

        var request = URLRequest(url: url)

        request.httpMethod = "PUT"

        request.setValue(
            "application/json",
            forHTTPHeaderField: "Content-Type"
        )

        request.setValue(
            "application/json",
            forHTTPHeaderField: "Accept"
        )

        request.setValue(
            "Bearer \(token)",
            forHTTPHeaderField: "Authorization"
        )

        request.httpBody = try JSONSerialization.data(
            withJSONObject: payload
        )

        print("ACTUALIZANDO REGISTRO:", apiRecordID)

        let (data, response) = try await URLSession.shared.data(
            for: request
        )

        guard let httpResponse = response as? HTTPURLResponse else {
            throw APIError.invalidResponse
        }

        print("CÓDIGO PUT:", httpResponse.statusCode)

        print(
            "RESPUESTA PUT:",
            String(data: data, encoding: .utf8) ?? ""
        )

        guard (200...299).contains(httpResponse.statusCode) else {
            throw APIError.serverError(httpResponse.statusCode)
        }

        print("REGISTRO ACTUALIZADO CORRECTAMENTE")
    }


    // MARK: - 7. ELIMINAR DATOS (DELETE /data/{id})

    func eliminarDatos(
        apiRecordID: String
    ) async throws {

        guard let url = URL(
            string: baseURL + "/data/" + apiRecordID
        ) else {
            throw APIError.invalidURL
        }

        guard let token = UserDefaults.standard.string(
            forKey: "authToken"
        ), !token.isEmpty else {
            throw APIError.missingToken
        }

        var request = URLRequest(url: url)

        request.httpMethod = "DELETE"

        request.setValue(
            "application/json",
            forHTTPHeaderField: "Accept"
        )

        request.setValue(
            "Bearer \(token)",
            forHTTPHeaderField: "Authorization"
        )

        print("ELIMINANDO REGISTRO:", apiRecordID)

        let (data, response) = try await URLSession.shared.data(
            for: request
        )

        guard let httpResponse = response as? HTTPURLResponse else {
            throw APIError.invalidResponse
        }

        print("CÓDIGO DELETE:", httpResponse.statusCode)

        print(
            "RESPUESTA DELETE:",
            String(data: data, encoding: .utf8) ?? ""
        )

        guard (200...299).contains(httpResponse.statusCode) else {
            throw APIError.serverError(httpResponse.statusCode)
        }

        print("REGISTRO ELIMINADO CORRECTAMENTE")
    }
    
    // MARK: - 8. OBTENER RANKING DESDE LA API

    func obtenerRanking() async throws -> [Ranking] {

        guard let url = URL(string: baseURL + "/data") else {
            throw APIError.invalidURL
        }

        guard let token = UserDefaults.standard.string(
            forKey: "authToken"
        ), !token.isEmpty else {
            throw APIError.missingToken
        }

        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        request.setValue(
            "Bearer \(token)",
            forHTTPHeaderField: "Authorization"
        )

        let (data, response) = try await URLSession.shared.data(
            for: request
        )

        guard let httpResponse = response as? HTTPURLResponse else {
            throw APIError.invalidResponse
        }

        guard (200...299).contains(httpResponse.statusCode) else {
            throw APIError.serverError(httpResponse.statusCode)
        }

        guard let registros = try JSONSerialization.jsonObject(
            with: data
        ) as? [[String: Any]] else {
            throw APIError.invalidResponse
        }

        // Obtener nombres desde las publicaciones.
        var nombresUsuarios: [String: String] = [:]

        for registro in registros {
            guard let payload = registro["payload"] as? [String: Any],
                  let tipo = payload["tipo"] as? String,
                  tipo == "publicacion",
                  let autorID = payload["authorID"] as? String,
                  let nombre = payload["userName"] as? String else {
                continue
            }

            nombresUsuarios[autorID] = nombre
        }

        // Guardar el progreso más reciente de cada reto y usuario.
        struct Progreso {
            let userID: String
            let retoID: Int
            let titulo: String
            let completado: Bool
            let puntos: Int
            let fecha: String
        }

        var ultimosProgresos: [String: Progreso] = [:]

        for registro in registros {

            guard let payload = registro["payload"] as? [String: Any],
                  let tipo = payload["tipo"] as? String,
                  tipo == "progreso_reto",
                  let userID = payload["userId"] as? String,
                  let retoID = payload["retoId"] as? Int,
                  let titulo = payload["titulo"] as? String,
                  let completado = payload["completado"] as? Bool,
                  let puntos = payload["puntosGanados"] as? Int else {
                continue
            }

            let fecha = registro["createdAt"] as? String ?? ""

            let progreso = Progreso(
                userID: userID,
                retoID: retoID,
                titulo: titulo,
                completado: completado,
                puntos: puntos,
                fecha: fecha
            )

            let clave = "\(userID)-\(retoID)-\(titulo)"

            if let anterior = ultimosProgresos[clave],
               anterior.fecha > fecha {
                continue
            }

            ultimosProgresos[clave] = progreso
        }

        // Sumar los puntos de cada usuario.
        var puntosUsuarios: [String: Int] = [:]

        for progreso in ultimosProgresos.values {
            if progreso.completado {
                puntosUsuarios[progreso.userID, default: 0] += progreso.puntos
            }
        }

        // Ordenar de mayor a menor.
        let usuariosOrdenados = puntosUsuarios.sorted {
            $0.value > $1.value
        }

        return usuariosOrdenados.enumerated().map { indice, elemento in

            let userID = elemento.key
            let nombre = nombresUsuarios[userID]
                ?? "Usuario \(userID.prefix(6))"

            return Ranking(
                position: indice + 1,
                userName: nombre,
                points: elemento.value,
                imageName: "person.circle.fill"
            )
        }
    }

    
}
