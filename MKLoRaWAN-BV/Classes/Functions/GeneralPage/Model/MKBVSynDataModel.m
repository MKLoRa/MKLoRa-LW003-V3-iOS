//
//  MKBVSynDataModel.m
//  MKLoRaWAN-BV
//
//  Created by Trae on 2026/11/22.
//

#import "MKBVSynDataModel.h"

#import "MKMacroDefines.h"

#import "MKBLEBaseSDKAdopter.h"

#import "MKLoRaSyncDatabaseManager.h"

#import "MKBVInterface.h"
#import "MKBVInterface+MKBVConfig.h"
#import "MKBVCentralManager.h"

@interface MKBVSynDataModel ()<mk_bv_storageDataDelegate>

@property (nonatomic, copy)void (^receiveHandler)(NSString *content);

@property (nonatomic, strong)NSDateFormatter *formatter;

@end

@implementation MKBVSynDataModel

#pragma mark - MKLoRaSynDataPageProtocol
- (void)readNumberOfDaysStoredData:(NSInteger)days
                          sucBlock:(void (^)(void))sucBlock
                       failedBlock:(void (^)(NSError * _Nonnull error))failedBlock {
    [MKBVInterface bv_readNumberOfDaysStoredData:days sucBlock:sucBlock failedBlock:failedBlock];
}

- (void)pauseSendLocalData:(BOOL)pause
                  sucBlock:(void (^)(void))sucBlock
               failedBlock:(void (^)(NSError * _Nonnull error))failedBlock {
    [MKBVInterface bv_pauseSendLocalData:pause sucBlock:sucBlock failedBlock:failedBlock];
}

- (void)clearAllDatasWithSucBlock:(void (^)(void))sucBlock
                      failedBlock:(void (^)(NSError * _Nonnull error))failedBlock {
    [MKBVInterface bv_clearAllDatasWithSucBlock:sucBlock failedBlock:failedBlock];
}

- (void)startReceiveStorageDataWithHandler:(void (^)(NSString * _Nonnull content))handler {
    self.receiveHandler = handler;
    [[MKBVCentralManager shared] notifyStorageData:YES];
    [MKBVCentralManager shared].dataDelegate = self;
}

- (void)stopReceiveStorageData {
    [[MKBVCentralManager shared] notifyStorageData:NO];
}

- (void)keepAlive {
    [MKBVInterface bv_readIndicatorSettingsWithSucBlock:^(id _Nonnull returnData){} failedBlock:^(NSError * _Nonnull error){}];
}

- (NSDictionary *)parseSynDataSummary:(NSString *)content {
    NSInteger number = [MKBLEBaseSDKAdopter getDecimalWithHex:content range:NSMakeRange(8, 2)];
    NSString *totalSum = [MKBLEBaseSDKAdopter getDecimalStringWithHex:content range:NSMakeRange(10, 4)];
    return @{
        @"dataNumber": @(number),
        @"totalSum": SafeStr(totalSum),
    };
}

- (NSArray<NSDictionary *> *)parseSynDataContent:(NSString *)content {
    content = [content substringFromIndex:10];
    
    NSInteger index = 0;
    NSMutableArray *dataList = [NSMutableArray array];
    for (NSInteger i = 0; i < content.length; i ++) {
        if (index >= content.length) {
            break;
        }
        NSInteger subLen = [MKBLEBaseSDKAdopter getDecimalWithHex:content range:NSMakeRange(index, 2)];
        index += 2;
        if (content.length < (index + subLen * 2)) {
            break;
        }
        NSString *subContent = [content substringWithRange:NSMakeRange(index, subLen * 2)];
        NSString *deviceType = [MKBLEBaseSDKAdopter getDecimalStringWithHex:subContent range:NSMakeRange(0, 2)];
        
        NSInteger time = [MKBLEBaseSDKAdopter getDecimalWithHex:subContent range:NSMakeRange(2, 8)];
        NSNumber *timezone = [MKBLEBaseSDKAdopter signedHexTurnString:[subContent substringWithRange:NSMakeRange(10, 2)]];
        self.formatter.timeZone = [NSTimeZone timeZoneForSecondsFromGMT:([timezone integerValue] * 0.5 * 60 * 60)];
        NSDate *date = [NSDate dateWithTimeIntervalSince1970:time];
        NSString *timestamp = [self.formatter stringFromDate:date];
        NSString *tempMac = [subContent substringWithRange:NSMakeRange(12, 12)];
        tempMac = [tempMac uppercaseString];
        NSString *macAddress = [NSString stringWithFormat:@"%@:%@:%@:%@:%@:%@",[tempMac substringWithRange:NSMakeRange(0, 2)],[tempMac substringWithRange:NSMakeRange(2, 2)],[tempMac substringWithRange:NSMakeRange(4, 2)],[tempMac substringWithRange:NSMakeRange(6, 2)],[tempMac substringWithRange:NSMakeRange(8, 2)],[tempMac substringWithRange:NSMakeRange(10, 2)]];
        
        NSNumber *rssi = [MKBLEBaseSDKAdopter signedHexTurnString:[subContent substringWithRange:NSMakeRange(24, 2)]];
        NSString *rawData = [subContent substringFromIndex:26];
        
        index += subLen * 2;
        NSDictionary *dic = @{
            @"timestamp":timestamp,
            @"timezone":[NSString stringWithFormat:@"%@",timezone],
            @"deviceType":deviceType,
            @"macAddress":macAddress,
            @"rssi":[NSString stringWithFormat:@"%@",rssi],
            @"rawData":subContent,
        };
        [dataList addObject:dic];
    }
    return dataList;
}

#pragma mark - 本地缓存
- (void)readLocalDataWithSucBlock:(void (^)(NSArray<NSDictionary *> * _Nonnull))sucBlock
                      failedBlock:(void (^)(NSError * _Nonnull))failedBlock {
    [MKLoRaSyncDatabaseManager readDataListWithDatabaseName:@"LoRaWANBVDB" tableName:@"LoRaWANBVTable" sucBlock:sucBlock failedBlock:failedBlock];
}

- (BOOL)clearLocalData {
    return [MKLoRaSyncDatabaseManager clearDataTableWithDatabaseName:@"LoRaWANBVDB" tableName:@"LoRaWANBVTable"];
}

- (void)saveLocalDataList:(NSArray<NSDictionary *> *)dataList
                 sucBlock:(void (^)(void))sucBlock
              failedBlock:(void (^)(NSError * _Nonnull error))failedBlock {
    [MKLoRaSyncDatabaseManager insertDataList:dataList databaseName:@"LoRaWANBVDB" tableName:@"LoRaWANBVTable" sucBlock:sucBlock failedBlock:failedBlock];
}

#pragma mark - 页面配置
- (NSString *)synDataPageTitle {
    return @"Local Data Sync";
}

- (NSString *)synDataPageExportFileName {
    return @"LoRaWAN-BV Data.txt";
}

- (NSString *)synDataPageDaysKey {
    return @"bv_readRecordDataDayNumKey";
}

- (NSString *)synDataPageTotalSumKey {
    return @"bv_recordDataTotalSumKey";
}

- (BOOL)synDataPageShowMacAddress {
    return YES;
}

- (BOOL)synDataPageShowRSSI {
    return YES;
}

- (BOOL)synDataPageShowDeviceType {
    return YES;
}

- (BOOL)synDataPageExportDetail {
    return NO;
}

- (BOOL)synDataPagePauseOnBack {
    return YES;
}

- (UIImage *)synDataPageIcon:(MKLoRaSynDataPageIconType)type {
    switch (type) {
        case MKLoRaSynDataPageIconTypeSyncEnable:
            return LOADICON(@"MKLoRaWAN-BV", @"MKBVSynDataModel", @"bv_sync_enableIcon.png");
        case MKLoRaSynDataPageIconTypeSyncDisable:
            return LOADICON(@"MKLoRaWAN-BV", @"MKBVSynDataModel", @"bv_sync_disableIcon.png");
        case MKLoRaSynDataPageIconTypeDeleteEnable:
            return LOADICON(@"MKLoRaWAN-BV", @"MKBVSynDataModel", @"bv_delete_enableIcon.png");
        case MKLoRaSynDataPageIconTypeDeleteDisable:
            return LOADICON(@"MKLoRaWAN-BV", @"MKBVSynDataModel", @"bv_delete_disableIcon.png");
        case MKLoRaSynDataPageIconTypeExportEnable:
            return LOADICON(@"MKLoRaWAN-BV", @"MKBVSynDataModel", @"bv_export_enableIcon.png");
        case MKLoRaSynDataPageIconTypeExportDisable:
            return LOADICON(@"MKLoRaWAN-BV", @"MKBVSynDataModel", @"bv_export_disableIcon.png");
        default:
            return nil;
    }
}

#pragma mark - mk_bv_storageDataDelegate
- (void)mk_bv_receiveStorageData:(NSString *)content {
    if (self.receiveHandler) {
        self.receiveHandler(content);
    }
}

#pragma mark - getter
- (NSDateFormatter *)formatter {
    if (!_formatter) {
        _formatter = [[NSDateFormatter alloc] init];
        _formatter.dateFormat = @"YYYY/MM/dd hh:mm:ss";
    }
    return _formatter;
}

@end
