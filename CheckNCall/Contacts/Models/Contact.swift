//
//  Contact.swift
//  CheckNCall
//
//  Created by sudhama on 09/11/18.
//  Copyright © 2018 Muzenly. All rights reserved.
//

import Foundation
import RealmSwift

class Contact: Object {
  @objc dynamic var contactId: String = "" // Unique identifier for the contact; UUID
  @objc dynamic var displayName: String = "" // NOT YET SURE IF WE HAVE THIS
  @objc dynamic var namePrefix: String = ""
  @objc dynamic var firstName: String = ""
  @objc dynamic var middleName: String = ""
  @objc dynamic var lastName: String = ""
  @objc dynamic var displayNumber: String = ""
  @objc dynamic var sortName: String = ""
  
  @objc dynamic var email: String = ""
  @objc dynamic var isBlocked: Bool = false
  @objc dynamic var isRegistered: Bool = false
  @objc dynamic var timesContacted: Int = 0 // to show frequent users
  let tags = List<String>() // user defined tags; to be used later to empower search
  let phones = List<PhoneDetails>() // list of numbers along with some details
  @objc dynamic var lastUpdatedTime: Int64 = 0
  
  override class func primaryKey() -> String? {
    return "contactId"
  }
}
