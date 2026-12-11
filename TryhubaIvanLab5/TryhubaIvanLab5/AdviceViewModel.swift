import Foundation
import Observation

enum AdviceViewState
{
    case Loading
    case Loaded([AdviceSlip])
    case Message(String)
}

@MainActor
@Observable
final class AdviceViewModel
{
    var SearchQuery = ""
    private(set) var State = AdviceViewState.Message("Get a random advice or search by keyword.")

    private let _adviceService = AdviceService()
    private var _nextRandomAdviceTime = ContinuousClock.now

    var IsLoading: Bool
    {
        if case .Loading = State
        {
            return true
        }

        return false
    }

    var CanSearch: Bool
    {
        return !IsLoading && SearchQuery.contains { character in character.isLetter || character.isNumber }
    }

    func ShowRandomAdvice() async
    {
        if IsLoading
        {
            return
        }

        State = .Loading

        do
        {
            try await Task.sleep(until: _nextRandomAdviceTime, clock: .continuous)
            let slip = try await _adviceService.GetRandomAdvice()
            _nextRandomAdviceTime = ContinuousClock.now + .seconds(2)
            State = .Loaded([slip])
        }
        catch
        {
            State = .Message(error.localizedDescription)
        }
    }

    func SearchAdvice() async
    {
        if !CanSearch
        {
            return
        }

        let query = SearchQuery.trimmingCharacters(in: .whitespacesAndNewlines)
        State = .Loading

        do
        {
            let slips = try await _adviceService.SearchAdvice(query: query)
            State = slips.isEmpty ? .Message("No advice found for \"\(query)\".") : .Loaded(slips)
        }
        catch
        {
            State = .Message(error.localizedDescription)
        }
    }
}
