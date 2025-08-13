//
//  CncUtils.swift
//  CheckNCall
//
//  Created by sudhama on 16/12/18.
//  Copyright © 2018 Muzenly. All rights reserved.
//

import Foundation

func getValueForUserDefault(key: String) -> String
{
  //This is implemented to share this preferences with the MuzenlyNotificationServiceExtension Target and the Muzenly App
  //This is local because this file is global and user defaults should not be exposed as a global is not a good practise
  let userDefaults = UserDefaults(suiteName: Constants.sharedPrefSuiteName)
  
  return String(describing: userDefaults?.value(forKey: key) != nil ? userDefaults!.value(forKey: key)! : "")
}
