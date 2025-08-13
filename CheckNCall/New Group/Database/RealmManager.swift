//
//  RealmManager.swift
//  CheckNCall
//
//  Created by sudhama on 16/12/18.
//  Copyright © 2018 Muzenly. All rights reserved.
//

import Foundation

import RealmSwift

class RealmManager {
  //being a class property is was causing crash,
  //to avoid crash on migration removing it as class propery
  //    var realm = try! Realm(configuration: Realm.Configuration(fileURL: URL(fileURLWithPath: (FileManager
  //        .default
  //        .containerURL(forSecurityApplicationGroupIdentifier: "group.com.muzenly.muzenlyapp")?.path)! + "/db.realm")))
  //
  //    }
  func getRealm() -> Realm{
    
    let config = Realm.Configuration(fileURL: (URL(fileURLWithPath: (FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: "group.com.muzenly.muzenlyapp")?.path)! + "/db.realm")), schemaVersion: 3, migrationBlock: { (migration, olderVersion) in
      if olderVersion < 3 {
        
      }
    }, deleteRealmIfMigrationNeeded: false)
    
    
    Realm.Configuration.defaultConfiguration = config
    
    
    do{
      let realm = try Realm ()
      return realm//self.realm
    }
    catch let error {
      print(error)
    }
    return try! Realm()
  }
  
  
  
  /**
   Delete local database
   */
  func deleteDatabase() {
    try! getRealm().write({
      getRealm().deleteAll()
    })
  }
  
  /**
   Save array of objects to database
   */
  func saveObjects(objs: [Object]) {
    try! getRealm().write({
      // If update = true, objects that are already in the Realm will be
      // updated instead of added a new.
      getRealm().add(objs, update: true)
    })
  }
  
  /**
   Returs an array as Results<object>?
   */
  func getObjects(type: Object.Type) -> Results<Object>? {
    return getRealm().objects(type)
    //        return realm.objects(type)
  }
  
  func saveObject(obj: Object){
    let objs: [Object] = [obj]
    try! getRealm().write({
      // If update = true, objects that are already in the Realm will be
      // updated instead of added a new.
      getRealm().add(objs, update: true)
    })
  }
}
