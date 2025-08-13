//
//  MucLightDelegate.swift
//  CheckNCall
//
//  Created by sudhama on 16/12/18.
//  Copyright © 2018 Muzenly. All rights reserved.
//


import Foundation
@objc protocol MucLightDelegate{
  @objc optional func memberApproved(meetup_id:String)
}
