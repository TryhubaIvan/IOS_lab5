import Foundation

struct AdviceService
{
    private let _baseAddress = "https://api.adviceslip.com/advice"

    func GetRandomAdvice() async throws -> AdviceSlip
    {
        let response: RandomAdviceResponse = try await SendRequest(address: _baseAddress)

        return response.Slip
    }

    func SearchAdvice(query: String) async throws -> [AdviceSlip]
    {
        let encodedQuery = query.addingPercentEncoding(withAllowedCharacters: .urlHostAllowed) ?? ""
        let response: SearchAdviceResponse = try await SendRequest(address: "\(_baseAddress)/search/\(encodedQuery)")

        return response.Slips ?? []
    }

    private func SendRequest<TResponse: Decodable>(address: String) async throws -> TResponse
    {
        guard let url = URL(string: address)
        else
        {
            throw URLError(.badURL)
        }

        let request = URLRequest(url: url, cachePolicy: .reloadIgnoringLocalCacheData, timeoutInterval: 10)
        let (data, _) = try await URLSession.shared.data(for: request)

        return try JSONDecoder().decode(TResponse.self, from: data)
    }
}
