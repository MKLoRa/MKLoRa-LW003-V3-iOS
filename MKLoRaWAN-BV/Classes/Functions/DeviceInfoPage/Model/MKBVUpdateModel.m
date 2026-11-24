//
//  MKBVUpdateModel.m
//  MKLoRaWAN-BV_Example
//
//  Created by aa on 2026/11/24.
//  Copyright © 2026 aadyx2007@163.com. All rights reserved.
//

#import "MKBVUpdateModel.h"

#import "MKBVCentralManager.h"

@implementation MKBVUpdateModel

- (BOOL)mk_lora_update_useDFUWapper {
    return NO;
}

- (CBPeripheral *)mk_lora_update_peripheral {
    return [MKBVCentralManager shared].peripheral;
}

- (NSString *)mk_lora_update_startDfuNotificationName {
    return @"mk_bv_startDfuProcessNotification";
}

- (void)mk_lora_update_centralManagerDealloc {
    [MKBVCentralManager sharedDealloc];
}

- (void)mk_lora_update_cleanUpAfterUpdate {
    [MKBVCentralManager sharedDealloc];
    [[NSNotificationCenter defaultCenter] postNotificationName:@"mk_bv_centralDeallocNotification" object:nil];
}

@end
