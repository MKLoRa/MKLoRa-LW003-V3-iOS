//
//  MKBVDebuggerModel.m
//  MKLoRaWAN-BV_Example
//
//  Created by aa on 2026/11/24.
//  Copyright © 2026 aadyx2007@163.com. All rights reserved.
//

#import "MKBVDebuggerModel.h"

#import "MKBVCentralManager.h"
#import "MKLoRaLogDatabaseManager.h"

@interface MKBVDebuggerModel ()<mk_bv_centralManagerLogDelegate>

@property (nonatomic, copy)void (^logBlock)(NSString *log);

@end

@implementation MKBVDebuggerModel

#pragma mark - MKLoRaDebuggerPageProtocol
- (void)fetchLogDataWithSucBlock:(void (^)(NSArray<NSDictionary *> * _Nonnull))sucBlock
                     failedBlock:(void (^)(NSError * _Nonnull))failedBlock {
    [MKLoRaLogDatabaseManager readLocalLogsWithMacAddress:self.macAddress
                                               databaseName:@"MKBVLogDB"
                                                  tableName:@"MKBVLogDataTable"
                                                   sucBlock:sucBlock
                                                failedBlock:failedBlock];
}

- (void)deleteAllLogsWithSucBlock:(void (^)(void))sucBlock
                      failedBlock:(void (^)(NSError * _Nonnull))failedBlock {
    [MKLoRaLogDatabaseManager deleteDatasWithMacAddress:self.macAddress
                                             databaseName:@"MKBVLogDB"
                                                tableName:@"MKBVLogDataTable"
                                                 sucBlock:sucBlock
                                              failedBlock:failedBlock];
}

- (void)insertLogDatas:(NSArray<NSDictionary *> *)logList
            macAddress:(NSString *)macAddress
             sucBlock:(void (^)(void))sucBlock
          failedBlock:(void (^)(NSError * _Nonnull))failedBlock {
    [MKLoRaLogDatabaseManager insertLogDatas:logList
                                 macAddress:macAddress
                               databaseName:@"MKBVLogDB"
                                  tableName:@"MKBVLogDataTable"
                                   sucBlock:sucBlock
                                failedBlock:failedBlock];
}

- (void)startDebuggerModeWithLogBlock:(void (^)(NSString * _Nonnull))logBlock {
    self.logBlock = logBlock;
    [MKBVCentralManager shared].logDelegate = self;
    [[MKBVCentralManager shared] notifyLogData:YES];
}

- (void)stopDebuggerMode {
    self.logBlock = nil;
    [[MKBVCentralManager shared] notifyLogData:NO];
}

#pragma mark - mk_bv_centralManagerLogDelegate
- (void)mk_bv_receiveLog:(NSString *)deviceLog {
    if (!self.logBlock || deviceLog.length == 0) {
        return;
    }
    self.logBlock(deviceLog);
}

- (BOOL)isDeviceConnected {
    return ([MKBVCentralManager shared].connectStatus == mk_bv_centralConnectStatusConnected);
}

#pragma mark - MKLoRaDebuggerPageProtocol optional
- (NSString *)debuggerModeStartNotificationName {
    return @"mk_bv_startDebuggerMode";
}

- (NSString *)debuggerModeStopNotificationName {
    return @"mk_bv_stopDebuggerMode";
}

- (NSString *)popToRootViewControllerNotificationName {
    return @"mk_bv_popToRootViewControllerNotification";
}

- (NSString *)peripheralConnectStateChangedNotificationName {
    return mk_bv_peripheralConnectStateChangedNotification;
}

@end
