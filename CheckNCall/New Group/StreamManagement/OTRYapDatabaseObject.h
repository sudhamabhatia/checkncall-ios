//
//  OTRYapDatabaseObject.h
//  CheckNCall
//
//  Created by sudhama on 16/12/18.
//  Copyright © 2018 Muzenly. All rights reserved.
//

@import Foundation;
@import YapDatabase;
@import Mantle;

#ifndef OTRYapDatabaseObject_h
#define OTRYapDatabaseObject_h

@protocol OTRYapDatabaseObjectProtocol <NSObject, NSCoding, NSCopying>
@required

@property (nonatomic, readonly) NSString *uniqueId;
@property (class, readonly) NSString *collection;

- (void)touchWithTransaction:(YapDatabaseReadWriteTransaction *)transaction;
- (void)saveWithTransaction:(YapDatabaseReadWriteTransaction *)transaction;
- (void)removeWithTransaction:(YapDatabaseReadWriteTransaction *)transaction;
/** This will fetch an updated (copied) instance of the object. If nil, it means it was deleted or not present in the db. */
- (nullable instancetype)refetchWithTransaction:(YapDatabaseReadTransaction *)transaction;

+ (nullable instancetype)fetchObjectWithUniqueID:(NSString*)uniqueID transaction:(YapDatabaseReadTransaction*)transaction;

@end

@interface OTRYapDatabaseObject : MTLModel <OTRYapDatabaseObjectProtocol>

- (instancetype)initWithUniqueId:(NSString *)uniqueId;

@end

#endif /* OTRYapDatabaseObject_h */
