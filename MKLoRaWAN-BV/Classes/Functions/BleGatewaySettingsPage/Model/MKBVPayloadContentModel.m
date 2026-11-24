//
//  MKBVPayloadContentModel.m
//  MKLoRaWAN-BV_Example
//
//  Created by aa on 2026/11/24.
//  Copyright © 2026 aadyx2007@163.com. All rights reserved.
//

#import "MKBVPayloadContentModel.h"

#import "MKBVBeaconContentController.h"
#import "MKBVUIDContentController.h"
#import "MKBVURLContentController.h"
#import "MKBVTLMContentController.h"
#import "MKBVBXPBeaconContentController.h"
#import "MKBVBXPInfoContentController.h"
#import "MKBVBXPAccContentController.h"
#import "MKBVBXPTHContentController.h"
#import "MKBVBXPButtonContentController.h"
#import "MKBVBXPTagContentController.h"
#import "MKBVOtherTypeContentController.h"

@implementation MKBVPayloadContentModel

- (UIViewController *)beaconContentViewController {
    return [[MKBVBeaconContentController alloc] init];
}

- (UIViewController *)uidContentViewController {
    return [[MKBVUIDContentController alloc] init];
}

- (UIViewController *)urlContentViewController {
    return [[MKBVURLContentController alloc] init];
}

- (UIViewController *)tlmContentViewController {
    return [[MKBVTLMContentController alloc] init];
}

- (UIViewController *)bxpBeaconContentViewController {
    return [[MKBVBXPBeaconContentController alloc] init];
}

- (UIViewController *)bxpInfoContentViewController {
    return [[MKBVBXPInfoContentController alloc] init];
}

- (UIViewController *)bxpAccContentViewController {
    return [[MKBVBXPAccContentController alloc] init];
}

- (UIViewController *)bxpTHContentViewController {
    return [[MKBVBXPTHContentController alloc] init];
}

- (UIViewController *)bxpButtonContentViewController {
    return [[MKBVBXPButtonContentController alloc] init];
}

- (UIViewController *)bxpTagContentViewController {
    return [[MKBVBXPTagContentController alloc] init];
}

- (UIViewController *)otherContentViewController {
    return [[MKBVOtherTypeContentController alloc] init];
}

- (BOOL)payloadContentPageShowNanoBeacon {
    return NO;
}

@end
