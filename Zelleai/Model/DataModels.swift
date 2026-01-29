//
//  Activity.swift
//  Zelleai
//
//  Created by Albert Q Park on 1/26/26.
//

import UIKit
import FoundationModels


enum PredictError: Error {
    case unkown
}

struct Context: Codable {
    let contact: [Participents]
    let activity: [PastActivity]

    static func getContext() throws -> Context  {
        let bundle = Bundle.main
        guard let url = bundle.url(forResource: "ContextMap", withExtension: "json") else {
            throw PredictError.unkown
        }
        guard let data = try? Data(contentsOf: url) else {
            throw PredictError.unkown
        }
        let decoder = JSONDecoder()
        let context = try decoder.decode(Context.self, from: data)
        return context
    }

    func contactListString() -> String {
        let encoder = JSONEncoder()
        guard let data = try? encoder.encode(contact),
              let jsonString = String(data: data, encoding: .utf8) else {
            return ""
        }

        return jsonString
    }

    func pastActivityString() -> String {
        let encoder = JSONEncoder()
        guard let data = try? encoder.encode(activity),
            let jsonString = String(data: data, encoding: .utf8) else {
            return ""
        }

        return jsonString
    }
}

enum ContactType: String, Codable {
    case phone
    case email
    case nickname
}

struct Participents: Equatable, Codable {
    var id: String
    let name: String
    let contact: String
    let type: ContactType
    let isZelle: Bool

    init(id: String, name: String, contact: String, type: ContactType, isZelle: Bool) {
        self.id = id
        self.name = name
        self.contact = contact
        self.type = type
        self.isZelle = isZelle
        Participents.contacts.append(self)
    }

    static var contacts = [Participents]()
    static var contactIDs: [String] {
        contacts.map(\.id)
    }
    static func findContacts(id: String) -> Participents {
        let contact = self.contacts.first {
            $0.id == id
        }
        guard let contact = contact else {
            return Participents(id: "", name: "", contact: "", type: .email, isZelle: false)
        }
        return contact
    }
}

enum ActivityType: String, CaseIterable {
    case send
    case request
}

@Generable
struct PossibleActivities : Equatable {
    @Guide(
        description: "target Participents searched by name or contact",
        .count(3),
        .element(.anyOf(Participents.contactIDs)))
    var possibleParticipentsID: [String]
    var possibleParticipents: [Participents] {
        possibleParticipentsID.compactMap { targetID in
            Participents.findContacts(id: targetID)
        }
    }

    @Guide(description: "Transaction user want to make",
           .count(3))
    var possibleActivites: [Activity]
}

struct PastActivity: Equatable, Codable {
    let activity: Activity
    let date: Date

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)

        // 1. Decode the Date using the context's date strategy
        let textFormattedDate = try container.decode(String.self, forKey: .date)
        let dateFormatter = DateFormatter()
        self.date = dateFormatter.date(from: textFormattedDate) ?? Date()

        // 2. Decode Activity by passing the same decoder
        // (This allows Activity to pull fields from the root level)
        self.activity = try Activity(from: decoder)
    }
}

@Generable
struct Activity: Equatable, Codable {
    @Guide(
        description: "single participent for send or multiple participent for request",
        .minimumCount(1),
        .element(.anyOf(Participents.contactIDs))
    )
    var participants: [String]
    var participantsObject: [Participents] {
        participants.compactMap { targetID in
            Participents.findContacts(id: targetID)
        }
    }

    @Guide(
        description: "send or recieve",
        .anyOf(ActivityType.allCases.map{ $0.rawValue })
    )
    var type: String
    var typeEnum: ActivityType {
        ActivityType(rawValue: type) ?? .send
    }

    @Guide(
        description: "value amount to send or request",
        .minimum(1.0),
        .maximum(10000.0)
    )
    var amount: Float

    @Guide(
        description: "small message to participent"
    )
    var memo: String
}
