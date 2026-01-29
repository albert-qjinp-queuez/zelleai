//
//  ZelleaiTests.swift
//  ZelleaiTests
//
//  Created by Albert Q Park on 1/26/26.
//

import Testing
@testable import Zelleai

struct ZelleaiTests {

    @Test func example() async throws {
        let context = try await Context.getContext()

        let findAndPredict = await FindAndPredict(context: context)

        await findAndPredict.prewarm()

        try await findAndPredict.findContact(userInput: "joson", count: 3)

        assert(findAndPredict.rawData?.isEmpty == false)
        print(findAndPredict.rawData)
    }

}
