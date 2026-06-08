//
//  NetworkError.swift
//  Test
//
//  Created by Lucio Botteri on 01/06/26.
//

import Foundation

enum NetworkError: Error, Equatable {
    case invalidURL
    case invalidResponse
    case unacceptableStatusCode(Int)
    case decodingFailed
}

extension NetworkError: LocalizedError {
    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "The request URL is invalid."
        case .invalidResponse:
            return "The server returned an invalid response."
        case .unacceptableStatusCode(let statusCode):
            return "The server returned an error. Status code: \(statusCode)."
        case .decodingFailed:
            return "We couldn't read the server response."
        }
    }
}
