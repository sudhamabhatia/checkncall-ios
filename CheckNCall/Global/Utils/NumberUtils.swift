//
//  NumberUtils.swift
//  CheckNCall
//
//  Created by sudhama on 16/12/18.
//  Copyright © 2018 Muzenly. All rights reserved.
//

import Foundation

extension Double
{
  /// Rounds the double to decimal places value
  func roundTo(places:Int) -> Double
  {
    let divisor = pow(10.0, Double(places))
    return (self * divisor).rounded() / divisor
  }
}
