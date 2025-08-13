//
//  OTRStreamManagementYapStorage.h
//  CheckNCall
//
//  Created by sudhama on 16/12/18.
//  Copyright © 2018 Muzenly. All rights reserved.
//  FOR THE RELEVANT XMPP DOCUMENTATION, REFER TO THE FOLLOWING
// https://xmpp.org/extensions/xep-0198.html
//

@import Foundation;
@import XMPPFramework;

@class YapDatabaseConnection;

#ifndef OTRStreamManagementYapStorage_h
#define OTRStreamManagementYapStorage_h
@interface OTRStreamManagementYapStorage : NSObject <XMPPStreamManagementStorage>

- (instancetype)initWithDatabaseConnection:(YapDatabaseConnection *)databaseConnection;

@property (nonatomic, strong, readonly) YapDatabaseConnection *databaseConnection;

@end

#endif /* OTRStreamManagementYapStorage_h */
