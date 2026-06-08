//
//  HTTPClient.swift
//  Test
//
//  Created by Lucio Botteri on 01/06/26.
//

import Foundation

protocol HTTPClient {
    func data(for request: URLRequest) async throws -> Data
}
