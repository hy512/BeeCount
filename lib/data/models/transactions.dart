

import 'package:beecount/data/db.dart';
import 'package:beecount/data/repositories/base_repository.dart';
import 'package:beecount/utils/type_utils.dart';
import '../../utils/hash_utils.dart';

class TransactionModel {
    final Transaction transaction;
    final BeeDatabase db;
    final BaseRepository repo;
    String? _accountName;
    
    TransactionModel({
        required this.db,
        required this.repo,
        required this.transaction,
    });

    set accountName(aName) => _accountName = aName;

    Future<String> get accountName async {
        final accountId = transaction.accountId;
        if (accountId == null) {
            return "";
        }
        if (_accountName != null) {
            return _accountName ?? "";
        }

        final statement = db.select(db.accounts);
        statement.where((cond) => cond.id.equals(accountId));
        _accountName = await statement.getSingleOrNull()
            .then((val) => val?.name ?? "");
        return _accountName ?? "";
    }

    Future<String> get txUid async {
        final t = this.transaction;
        if (t.txUid != null) {
            return t.txUid??"";
        }

        final txHappendDate = t.happenedAt != null
            ? dateFormatIsoShortDate(t.happenedAt)
            : dateMinIsoShortDate();
        final txCreateAt = t.createAt ?? dateMinZeroDateTime();
        final txCreateAtLong = dateFormatTightDateLongTime(txCreateAt);
        final accountName = await this.accountName;
        final txType = t.type;
        final txAmount = t.amount;
        final ledgerId = t.ledgerId;

        var txUid = txHappendDate.toString()
            + txCreateAtLong
            + ledgerId.toString()
            + accountName
            + txType
            + txAmount.toString();

        return md5base64(txUid);
    }
}