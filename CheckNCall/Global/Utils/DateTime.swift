//
//  DateTime.swift
//  CheckNCall
//
//  Created by sudhama on 16/12/18.
//  Copyright © 2018 Muzenly. All rights reserved.
//

import Foundation

class DateTime {
  static func getTimestampInMillis() -> Int64! {
    return Int64(NSDate().timeIntervalSince1970 * 1000)
  }
  
  static func getTimesatampInMillis(xmppDateTime:String) -> Double{
    let formatter = ISO8601DateFormatter()
    formatter.formatOptions = [.withFullDate,
                               .withTime,
                               .withDashSeparatorInDate,
                               .withColonSeparatorInTime]
    let date = formatter.date(from: xmppDateTime)
    return Double(((date?.timeIntervalSince1970)!*1000).rounded())
  }
  
}
