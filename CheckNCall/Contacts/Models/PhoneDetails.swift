//
//  PhoneDetails.swift
//  CheckNCall
//
//  Created by sudhama on 09/11/18.
//  Copyright © 2018 Muzenly. All rights reserved.
//

import Foundation
import RealmSwift

class PhoneDetails: Object {
  @objc dynamic var id: String = "" // UUID for that number
  @objc dynamic var number: String = ""
  @objc dynamic var label: String = ""
  @objc dynamic var countryCode: String = ""
  var parentContact = LinkingObjects(fromType: Contact.self, property: "phones")
}
