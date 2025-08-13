//
//  OTRStreamManagementStorageObject.h
//  CheckNCall
//
//  Created by sudhama on 16/12/18.
//  Copyright © 2018 Muzenly. All rights reserved.
//

#import "OTRYapDatabaseObject.h"

#ifndef OTRStreamManagementStorageObject_h
#define OTRStreamManagementStorageObject_h


#endif /* OTRStreamManagementStorageObject_h */

@interface OTRStreamManagementStorageObject : OTRYapDatabaseObject

//Use account uniqueId as the actual unique for faster lookup

@property (nonatomic) uint32_t timeout;
@property (nonatomic) uint32_t lastHandledByClient;
@property (nonatomic) uint32_t lastHandledByServer;
@property (nonatomic, strong) NSDate *lastDisconnectDate;
@property (nonatomic, strong) NSString *resumptionId;
@property (nonatomic, strong) NSArray *pendingOutgoingStanzasArray;

@end
