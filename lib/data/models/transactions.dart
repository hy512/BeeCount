
import 'package:drift/drift.dart' as d;

import '../../../utils/type_utils.dart';
import '../../data/db.dart';
import '../../data/repositories/base_repository.dart';
import '../../utils/hash_utils.dart';

class TransactionModel {
    static final ID_NULL = BLANK_INT;
    Transaction? transaction;
    final BeeDatabase db;
    final BaseRepository repo;
    String? _accountName;

    TransactionModel({
        required this.db,
        required this.repo,
        this.transaction,
    });

    set accountName(aName) => _accountName = aName;

    Future<String> get accountName async {
        final accountId = transaction?.accountId;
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
        if (t == null || t.txUid != null) {
            return t?.txUid??"";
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

    Future<String> makeUid({
        required DateTime happenedAt,
        DateTime? createAt,
        String? accountName,
        int? accountId,
        required int ledgerId,
        required String type,
        required double amount,
    }) async {
        if (accountName == null) {
            if (accountId == null) {
                return BLANK_STRING;
            }
            final statement = db.select(db.accounts);
            statement.where((cond) => cond.id.equals(accountId));
            accountName = await statement.getSingleOrNull()
                .then((val) => val?.name ?? "");
        }
        if (accountName != null) {
            var txUid = dateFormatIsoShortDate(happenedAt).toString()
                + dateFormatTightDateLongTime(createAt ?? dateMinZeroDateTime())
                + ledgerId.toString()
                + accountName
                + type
                + amount.toString();
            return md5base64(txUid);
        }
        return BLANK_STRING;
    }

    Future<Transaction> save() async {
        if (transaction != null) {
            if (transaction?.id == BLANK_INT) {
                var tx = transaction!;

                var createAt = DateTime.now();
                var txUid = await makeUid(
                    ledgerId: tx.ledgerId,
                    type: tx.type,
                    amount: tx.amount,
                    accountId: tx.accountId,
                    happenedAt: tx.happenedAt,
                    createAt: createAt,
                );
                var transactionId = await db.into(db.transactions)
                    .insert(TransactionsCompanion.insert(
                        ledgerId: tx.ledgerId,
                        type: tx.type,
                        amount: tx.amount,
                        categoryId: d.Value(tx.categoryId),
                        accountId: d.Value(tx.accountId),
                        toAccountId: d.Value(tx.toAccountId),
                        happenedAt: d.Value(tx.happenedAt),
                        note: d.Value(tx.note),
                        createAt: d.Value(createAt),
                        txUid: d.Value(txUid),
                    ));

                tx = Transaction(
                    id: transactionId,
                    ledgerId: tx.ledgerId,
                    type: tx.type,
                    amount: tx.amount,
                    categoryId: tx.categoryId,
                    accountId: tx.accountId,
                    toAccountId: tx.toAccountId,
                    happenedAt: tx.happenedAt,
                    note: tx.note,
                    createAt: createAt,
                    txUid: txUid,
                );
                this.transaction = tx;
            }
            return this.transaction!;
        }

        return Transaction(
            id: BLANK_INT,
            ledgerId: BLANK_INT,
            type: BLANK_STRING,
            amount: BLANK_DOUBLE,
            happenedAt: dateMinZeroDateTime(),
        );
    }
}