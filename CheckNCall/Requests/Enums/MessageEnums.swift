//
//  MessageEnums.swift
//  CheckNCall
//
//  Created by sudhama on 16/12/18.
//  Copyright © 2018 Muzenly. All rights reserved.
//

import Foundation

enum MessageTypes : Int
{
  case text = 1
  case images = 2
  case location = 3
  case paymentRequest = 4
  case paymentProcess = 5
  case paymentStatusType = 6
  case meetupStatus = 7
  case replyWithText = 8
  case replyWithImg = 9
  case replyWithLocation = 10
  case url = 11
  case replyWithURL = 12
  case date = 13
  case video = 14
  //added after updation in meetupJoin view
  //which sends,receives and shows additional user info
  case meetupStatusNew = 27
}

enum MessageStatus : String
{
  case sending = "Sending" // outgoing
  case sent = "Sent" // outgoing
  case failed = "Failed" // outgoing
  case delivered = "Delivered" // outgoing
  case received = "Received" // incoming
  case read = "Read" // incoming and outgoing
  case uploading = "Uploading" // outgoing image
}

enum LoadingMsgStatus : String
{
  case loading = "Loading"
  case loaded = "Loaded"
  case notLoaded = "Not Loaded"
}

enum ChatAuthStatus : String
{
  case accepted = "ACCEPTED"
  case blocked = "BLOCKED"
  case unknown = "UNKNOWN"
}


enum ConversationTypes : Int
{
  case connect = 1
  case post = 2
  case meetup = 3
  
  init(rawValue : Int)
  {
    switch(rawValue)
    {
    case 1: self = .connect
    case 2: self = .post
    case 3: self = .meetup
    default: self = .connect
    }
  }
}

enum ChatMuteOptions : Int
{
  case none = 0
  case hours = 1 //Default Hours value will be 8
  case week = 2
  case month = 3
  
  init(rawValue : Int)
  {
    switch(rawValue)
    {
    case 1: self = .hours
    case 2: self = .week
    case 3: self = .month
    default: self = .none
    }
  }
}
