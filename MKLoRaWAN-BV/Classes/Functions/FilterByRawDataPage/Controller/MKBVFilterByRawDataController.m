//
//  MKBVFilterByRawDataController.m
//  MKLoRaWAN-BV_Example
//
//  Created by aa on 2022/3/18.
//  Copyright © 2022 aadyx2007@163.com. All rights reserved.
//

#import "MKBVFilterByRawDataController.h"
#import "MKBVFilterByRawDataModel.h"

@implementation MKBVFilterByRawDataController

- (instancetype)init {
    MKBVFilterByRawDataModel *model = [[MKBVFilterByRawDataModel alloc] init];
    self = [super initWithProtocol:model];
    return self;
}

@end
