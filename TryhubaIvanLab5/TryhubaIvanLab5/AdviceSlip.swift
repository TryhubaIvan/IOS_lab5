struct AdviceSlip: Decodable
{
    let Id: Int
    let Advice: String

    private enum CodingKeys: String, CodingKey
    {
        case Id = "id"
        case Advice = "advice"
    }
}

struct RandomAdviceResponse: Decodable
{
    let Slip: AdviceSlip

    private enum CodingKeys: String, CodingKey
    {
        case Slip = "slip"
    }
}

struct SearchAdviceResponse: Decodable
{
    let Slips: [AdviceSlip]?

    private enum CodingKeys: String, CodingKey
    {
        case Slips = "slips"
    }
}
