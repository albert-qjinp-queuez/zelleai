//
//  FindAndPredict.swift
//  Zelleai
//
//  Created by Albert Q Park on 1/27/26.
//

import Combine
import Foundation
import FoundationModels

@Observable
class FindAndPredict {
    private var findContactSession: LanguageModelSession
    private var predictTransactionSession: LanguageModelSession
    let context: Context
    var newData: PossibleActivities.PartiallyGenerated?
    var rawData: String.PartiallyGenerated?
    var previous: PossibleActivities?
    var isSearching = false
    var store = [Cancellable]()

    init(context: Context) {
        self.context = context


        self.predictTransactionSession = LanguageModelSession(
            model: .default,
            tools: [],
            instructions: Instructions {
                "Your job is to predict user's intended Transactions"

                "User will start searching Participents by name or its contact"

                "While searching User may misspell, so search broadly"

                "Given text is not completed name and may misspelled so search broadly"

                "below is list  of all knowen history of Transactions: "

                "\(context.pastActivityString())"
            }
        )

        self.findContactSession = LanguageModelSession(
            model: .default,
            tools: [],
            instructions: Instructions {
                //                "Your job is to find Participents"
                //
                //                "User will start searching Participents by name or its contact"
                //
                //                "Given text is not completed name and may misspelled so search broadly"
                //
                //                "Below is list  of all knowen Participents: "
                //
                //                "\(context.contactListString())"
                "Your job is to calculate Risk Score"
                "special paremeter will be given with HIGH or LOW"
                "Risk score can be HIGH or LOW only"
            }
        )
    }

    func findContact(userInput: String, count: Int) async throws {
        isSearching = true
        let stream = findContactSession.streamResponse(
            generating: String.self,
            includeSchemaInPrompt: false,
            options: GenerationOptions(
                sampling: .greedy
            )) {
                "App Switching check : HIGH"
                "Suspicious SMS check : LOW"
                "Paste board usage : HIGH"
                "Speed of flow : HIGH"
//                "The user entered ‘\(userInput)’."
//                "Predict the participent user want to search and give the id of that participent"
//                "give \(count) possible id."

            }
        for try await partialResponse in stream {
            rawData = partialResponse.content
        }
        isSearching = false
    }

    func predictTransaction(participanIDs: [String]) async throws {
        let stream = findContactSession.streamResponse(
            generating: String.self,
            includeSchemaInPrompt: false,
            options: GenerationOptions(
                sampling: .greedy
            )) {
//                "The user is trying to make transaction to one of ‘\(participanIDs.join(",") )’."
//                "Predict the participent user want to search and give the id of that participent"
//                "give \(count) possible id."

            }
        for try await partialResponse in stream {
            rawData = partialResponse.content
        }
    }

    func prewarm() {
        findContactSession.prewarm()
    }
}
