"
I hold the descriptions that the official tests of Kaitai Struct want to be refused, or loaded with a warning. My methods are made by KSOfficialTestGenerator: do not edit them, generate them again.

They come from https://github.com/kaitai-io/kaitai_struct_tests, commit 8c9dc3dca19b865ab2be69e26decebd7cb693be1, copyright 2019 Kaitai Project, under the MIT licence. The file NOTICE has its text.
"
Class {
	#name : 'KSOfficialRefusalTest',
	#superclass : 'KSRefusalCase',
	#category : 'Kaitai-Tests-Official',
	#package : 'Kaitai-Tests-Official'
}

{ #category : 'tests' }
KSOfficialRefusalTest >> testAttrBadId [

	self refuse: 'attr_bad_id' at: #( '/seq/0/id' )
]

{ #category : 'tests' }
KSOfficialRefusalTest >> testAttrBadIf [

	self refuse: 'attr_bad_if' at: #( '/seq/0/if' )
]

{ #category : 'tests' }
KSOfficialRefusalTest >> testAttrBadIf2 [

	self refuse: 'attr_bad_if2' at: #( '/types/foo_type/instances/foo/if' )
]

{ #category : 'tests' }
KSOfficialRefusalTest >> testAttrBadKey [

	self refuse: 'attr_bad_key' at: #( '/seq/1/blah' )
]

{ #category : 'tests' }
KSOfficialRefusalTest >> testAttrBadPadRightNeg [

	self refuse: 'attr_bad_pad_right_neg' at: #( '/seq/0/pad-right' )
]

{ #category : 'tests' }
KSOfficialRefusalTest >> testAttrBadPadRightOver255 [

	self refuse: 'attr_bad_pad_right_over_255' at: #( '/seq/0/pad-right' )
]

{ #category : 'tests' }
KSOfficialRefusalTest >> testAttrBadSize [

	self refuse: 'attr_bad_size' at: #( '/seq/0/size' )
]

{ #category : 'tests' }
KSOfficialRefusalTest >> testAttrBadSizeStr [

	self refuse: 'attr_bad_size_str' at: #( '/seq/0/size' )
]

{ #category : 'tests' }
KSOfficialRefusalTest >> testAttrBadTerminatorNeg [

	self refuse: 'attr_bad_terminator_neg' at: #( '/seq/0/terminator' )
]

{ #category : 'tests' }
KSOfficialRefusalTest >> testAttrBadTerminatorOver255 [

	self refuse: 'attr_bad_terminator_over_255' at: #( '/seq/0/terminator' )
]

{ #category : 'tests' }
KSOfficialRefusalTest >> testAttrBadToString [

	self refuse: 'attr_bad_to_string' at: #( '/to-string' )
]

{ #category : 'tests' }
KSOfficialRefusalTest >> testAttrBadValidAnyOf [

	self refuse: 'attr_bad_valid_any_of' at: #( '/seq/0/valid/any-of/2' )
]

{ #category : 'tests' }
KSOfficialRefusalTest >> testAttrBadValidEqLong [

	self refuse: 'attr_bad_valid_eq_long' at: #( '/seq/0/valid/eq' )
]

{ #category : 'tests' }
KSOfficialRefusalTest >> testAttrBadValidEqShort [

	self refuse: 'attr_bad_valid_eq_short' at: #( '/seq/0/valid' )
]

{ #category : 'tests' }
KSOfficialRefusalTest >> testAttrBadValidExpr [

	self refuse: 'attr_bad_valid_expr' at: #( '/seq/0/valid/expr' )
]

{ #category : 'tests' }
KSOfficialRefusalTest >> testAttrBadValidInEnumFalse [

	self refuse: 'attr_bad_valid_in_enum_false' at: #( '/seq/0/valid/in-enum' )
]

{ #category : 'tests' }
KSOfficialRefusalTest >> testAttrBadValidInEnumNoEnum [

	self refuse: 'attr_bad_valid_in_enum_no_enum' at: #( '/seq/0/valid/in-enum' )
]

{ #category : 'tests' }
KSOfficialRefusalTest >> testAttrBadValidRange [

	self refuse: 'attr_bad_valid_range' at: #( '/seq/0/valid/min' '/seq/0/valid/max' )
]

{ #category : 'tests' }
KSOfficialRefusalTest >> testAttrBadValidRepeatEqShort [

	self refuse: 'attr_bad_valid_repeat_eq_short' at: #( '/seq/0/valid' )
]

{ #category : 'tests' }
KSOfficialRefusalTest >> testAttrIntWoDefaultEndian [

	self refuse: 'attr_int_wo_default_endian' at: #( '/seq/0/type' )
]

{ #category : 'tests' }
KSOfficialRefusalTest >> testAttrInvalidRepeatExpr [

	self refuse: 'attr_invalid_repeat_expr' at: #( '/seq/0/repeat-expr' )
]

{ #category : 'tests' }
KSOfficialRefusalTest >> testAttrInvalidRepeatUntil [

	self refuse: 'attr_invalid_repeat_until' at: #( '/seq/0/repeat-until' )
]

{ #category : 'tests' }
KSOfficialRefusalTest >> testAttrInvalidSwitchEq [

	self refuse: 'attr_invalid_switch_eq' at: #( '/seq/1/type/cases/"foo"' )
]

{ #category : 'tests' }
KSOfficialRefusalTest >> testAttrInvalidSwitchInner [

	self refuse: 'attr_invalid_switch_inner' at: #( '/seq/1/size' )
]

{ #category : 'tests' }
KSOfficialRefusalTest >> testEncodingMetaBad [

	self warn: 'encoding_meta_bad' at: #( '/meta/encoding' )
]

{ #category : 'tests' }
KSOfficialRefusalTest >> testEncodingMetaWarnings [

	self warn: 'encoding_meta_warnings' at: #( '/meta/encoding' '/types/warning2/meta/encoding' )
]

{ #category : 'tests' }
KSOfficialRefusalTest >> testEncodingStrBad [

	self warn: 'encoding_str_bad' at: #( '/seq/1/encoding' '/instances/baz/encoding' )
]

{ #category : 'tests' }
KSOfficialRefusalTest >> testEncodingStrMissing [

	self refuse: 'encoding_str_missing' at: #( '/seq/0' '/seq/1' '/instances/baz' )
]

{ #category : 'tests' }
KSOfficialRefusalTest >> testEncodingStrWarnings [

	self
		warn: 'encoding_str_warnings'
		at: #( '/seq/1/encoding' '/seq/2/encoding' '/instances/alias/encoding' '/instances/wrong_case/encoding' )
]

{ #category : 'tests' }
KSOfficialRefusalTest >> testEnumBadTypeInstValue [

	self refuse: 'enum_bad_type_inst_value' at: #( '/instances/foo/enum' )
]

{ #category : 'tests' }
KSOfficialRefusalTest >> testEnumBadTypeSeqBytes [

	self refuse: 'enum_bad_type_seq_bytes' at: #( '/seq/0/enum' )
]

{ #category : 'tests' }
KSOfficialRefusalTest >> testEnumBadTypeSeqUsertype [

	self refuse: 'enum_bad_type_seq_usertype' at: #( '/seq/0/enum' )
]

{ #category : 'tests' }
KSOfficialRefusalTest >> testEnumMemberNameBad [

	self refuse: 'enum_member_name_bad' at: #( '/enums/animal/101' )
]

{ #category : 'tests' }
KSOfficialRefusalTest >> testEnumMemberNameDup [

	self refuse: 'enum_member_name_dup' at: #( '/enums/animal/101' )
]

{ #category : 'tests' }
KSOfficialRefusalTest >> testEnumNameBad [

	self refuse: 'enum_name_bad' at: #( '/enums/&aa' )
]

{ #category : 'tests' }
KSOfficialRefusalTest >> testEnumUnknownInstValue [

	self refuse: 'enum_unknown_inst_value' at: #( '/instances/should_fail/enum' )
]

{ #category : 'tests' }
KSOfficialRefusalTest >> testEnumUnknownSeq [

	self refuse: 'enum_unknown_seq' at: #( '/seq/0/enum' )
]

{ #category : 'tests' }
KSOfficialRefusalTest >> testEnumUnquotedNull [

	self refuse: 'enum_unquoted_null' at: #( '/enums/foo/0' )
]

{ #category : 'tests' }
KSOfficialRefusalTest >> testExprBadIdInstValue [

	self refuse: 'expr_bad_id_inst_value' at: #( '/instances/foo/value' )
]

{ #category : 'tests' }
KSOfficialRefusalTest >> testExprBadIdSize [

	self refuse: 'expr_bad_id_size' at: #( '/seq/0/size' )
]

{ #category : 'tests' }
KSOfficialRefusalTest >> testExprBadNot [

	self refuse: 'expr_bad_not' at: #( '/instances/bad_not/value' )
]

{ #category : 'tests' }
KSOfficialRefusalTest >> testExprBrokenInstValue [

	self refuse: 'expr_broken_inst_value' at: #( '/instances/foo/value' )
]

{ #category : 'tests' }
KSOfficialRefusalTest >> testExprBrokenKindStrUnclosed [

	self refuse: 'expr_broken_kind_str_unclosed' at: #( '/instances/qux/value' )
]

{ #category : 'tests' }
KSOfficialRefusalTest >> testExprBrokenKindUnbalanced [

	self refuse: 'expr_broken_kind_unbalanced' at: #( '/seq/0/size' )
]

{ #category : 'tests' }
KSOfficialRefusalTest >> testExprBrokenKindWrongAnd [

	self refuse: 'expr_broken_kind_wrong_and' at: #( '/instances/both/value' )
]

{ #category : 'tests' }
KSOfficialRefusalTest >> testExprBrokenSwitchCases [

	self refuse: 'expr_broken_switch_cases' at: #( '/seq/1/type/cases/^AHEM' )
]

{ #category : 'tests' }
KSOfficialRefusalTest >> testExprBrokenSwitchOn [

	self refuse: 'expr_broken_switch_on' at: #( '/seq/0/type/switch-on' )
]

{ #category : 'tests' }
KSOfficialRefusalTest >> testExprBrokenSwitchParamsCall [

	self refuse: 'expr_broken_switch_params_call' at: #( '/seq/0/type/cases/42' )
]

{ #category : 'tests' }
KSOfficialRefusalTest >> testExprBrokenValidEqLong [

	self refuse: 'expr_broken_valid_eq_long' at: #( '/seq/0/valid/eq' )
]

{ #category : 'tests' }
KSOfficialRefusalTest >> testExprBrokenValidEqShort [

	self refuse: 'expr_broken_valid_eq_short' at: #( '/seq/0/valid' )
]

{ #category : 'tests' }
KSOfficialRefusalTest >> testExprBytesToSArg0 [

	self refuse: 'expr_bytes_to_s_arg0' at: #( '/instances/bad/value' )
]

{ #category : 'tests' }
KSOfficialRefusalTest >> testExprBytesToSArg2 [

	self refuse: 'expr_bytes_to_s_arg2' at: #( '/instances/bad/value' )
]

{ #category : 'tests' }
KSOfficialRefusalTest >> testExprBytesToSDynamicEncoding [

	self refuse: 'expr_bytes_to_s_dynamic_encoding' at: #( '/instances/bad/value' )
]

{ #category : 'tests' }
KSOfficialRefusalTest >> testExprBytesToSType [

	self refuse: 'expr_bytes_to_s_type' at: #( '/instances/bad/value' )
]

{ #category : 'tests' }
KSOfficialRefusalTest >> testExprCastTypeUnknown [

	self refuse: 'expr_cast_type_unknown' at: #( '/instances/foo_bar/value' )
]

{ #category : 'tests' }
KSOfficialRefusalTest >> testExprCompareEnum [

	self refuse: 'expr_compare_enum' at: #( '/seq/1/if' )
]

{ #category : 'tests' }
KSOfficialRefusalTest >> testExprCompareEnum2 [

	self refuse: 'expr_compare_enum2' at: #( '/seq/1/if' )
]

{ #category : 'tests' }
KSOfficialRefusalTest >> testExprEnumMemberUnknown [

	self refuse: 'expr_enum_member_unknown' at: #( '/instances/not_an_animal/value' )
]

{ #category : 'tests' }
KSOfficialRefusalTest >> testExprEnumUnknown [

	self refuse: 'expr_enum_unknown' at: #( '/seq/1/if' )
]

{ #category : 'tests' }
KSOfficialRefusalTest >> testExprFieldUnknownEndianSwitchCases [

	self refuse: 'expr_field_unknown_endian_switch_cases' at: #( '/meta/endian/cases/qux' )
]

{ #category : 'tests' }
KSOfficialRefusalTest >> testExprFieldUnknownEndianSwitchOn [

	self refuse: 'expr_field_unknown_endian_switch_on' at: #( '/meta/endian/switch-on' )
]

{ #category : 'tests' }
KSOfficialRefusalTest >> testExprFieldUnknownIfInstPos [

	self refuse: 'expr_field_unknown_if_inst_pos' at: #( '/instances/foo/if' )
]

{ #category : 'tests' }
KSOfficialRefusalTest >> testExprFieldUnknownIfInstValue [

	self refuse: 'expr_field_unknown_if_inst_value' at: #( '/instances/foo/if' )
]

{ #category : 'tests' }
KSOfficialRefusalTest >> testExprFieldUnknownIfSeq [

	self refuse: 'expr_field_unknown_if_seq' at: #( '/seq/0/if' )
]

{ #category : 'tests' }
KSOfficialRefusalTest >> testExprFieldUnknownInstValueEnum [

	self refuse: 'expr_field_unknown_inst_value_enum' at: #( '/instances/foo/value' )
]

{ #category : 'tests' }
KSOfficialRefusalTest >> testExprFieldUnknownParamsCall [

	self refuse: 'expr_field_unknown_params_call' at: #( '/seq/0/type' )
]

{ #category : 'tests' }
KSOfficialRefusalTest >> testExprFieldUnknownSwitchCases [

	self refuse: 'expr_field_unknown_switch_cases' at: #( '/seq/1/type/cases/ahem' )
]

{ #category : 'tests' }
KSOfficialRefusalTest >> testExprFieldUnknownSwitchOn [

	self refuse: 'expr_field_unknown_switch_on' at: #( '/seq/0/type/switch-on' )
]

{ #category : 'tests' }
KSOfficialRefusalTest >> testExprFieldUnknownSwitchParamsCall [

	self refuse: 'expr_field_unknown_switch_params_call' at: #( '/seq/0/type/cases/true' )
]

{ #category : 'tests' }
KSOfficialRefusalTest >> testExprFieldUnknownValidAnyOf [

	self refuse: 'expr_field_unknown_valid_any_of' at: #( '/seq/0/valid/any-of/1' '/seq/0/valid/any-of/3' )
]

{ #category : 'tests' }
KSOfficialRefusalTest >> testExprFieldUnknownValidEqLong [

	self refuse: 'expr_field_unknown_valid_eq_long' at: #( '/seq/0/valid/eq' )
]

{ #category : 'tests' }
KSOfficialRefusalTest >> testExprFieldUnknownValidEqShort [

	self refuse: 'expr_field_unknown_valid_eq_short' at: #( '/seq/0/valid' )
]

{ #category : 'tests' }
KSOfficialRefusalTest >> testExprFieldUnknownValidExpr [

	self refuse: 'expr_field_unknown_valid_expr' at: #( '/seq/0/valid/expr' )
]

{ #category : 'tests' }
KSOfficialRefusalTest >> testExprFieldUnknownValidRange [

	self refuse: 'expr_field_unknown_valid_range' at: #( '/seq/0/valid/min' '/seq/0/valid/max' )
]

{ #category : 'tests' }
KSOfficialRefusalTest >> testExprSizeofValueDynamic1 [

	self refuse: 'expr_sizeof_value_dynamic1' at: #( '/instances/self_sizeof/value' )
]

{ #category : 'tests' }
KSOfficialRefusalTest >> testExprSizeofValueDynamic2 [

	self refuse: 'expr_sizeof_value_dynamic2' at: #( '/instances/body_sizeof/value' )
]

{ #category : 'tests' }
KSOfficialRefusalTest >> testExprUnknownMethod1 [

	self refuse: 'expr_unknown_method1' at: #( '/instances/foo/value' )
]

{ #category : 'tests' }
KSOfficialRefusalTest >> testExprUnknownMethod2 [

	self refuse: 'expr_unknown_method2' at: #( '/instances/foo/value' )
]

{ #category : 'tests' }
KSOfficialRefusalTest >> testIdClashParamsVsInstPos [

	self refuse: 'id_clash_params_vs_inst_pos' at: #( '/instances/foo' )
]

{ #category : 'tests' }
KSOfficialRefusalTest >> testIdClashParamsVsInstValue [

	self refuse: 'id_clash_params_vs_inst_value' at: #( '/instances/bar' )
]

{ #category : 'tests' }
KSOfficialRefusalTest >> testIdClashParamsVsSeq [

	self refuse: 'id_clash_params_vs_seq' at: #( '/seq/0/id' )
]

{ #category : 'tests' }
KSOfficialRefusalTest >> testIdClashSeqVsInstPos [

	self refuse: 'id_clash_seq_vs_inst_pos' at: #( '/instances/foo' )
]

{ #category : 'tests' }
KSOfficialRefusalTest >> testIdClashSeqVsInstValue [

	self refuse: 'id_clash_seq_vs_inst_value' at: #( '/instances/bar' )
]

{ #category : 'tests' }
KSOfficialRefusalTest >> testIdDupParams [

	self refuse: 'id_dup_params' at: #( '/params/2/id' )
]

{ #category : 'tests' }
KSOfficialRefusalTest >> testIdDupSeq [

	self refuse: 'id_dup_seq' at: #( '/seq/2/id' )
]

{ #category : 'tests' }
KSOfficialRefusalTest >> testInstanceNameBad [

	self refuse: 'instance_name_bad' at: #( '/instances/_meh' )
]

{ #category : 'tests' }
KSOfficialRefusalTest >> testInstancePosBad [

	self refuse: 'instance_pos_bad' at: #( '/instances/foo/pos' )
]

{ #category : 'tests' }
KSOfficialRefusalTest >> testInstanceValueNull [

	self refuse: 'instance_value_null' at: #( '/instances/foo/value' )
]

{ #category : 'tests' }
KSOfficialRefusalTest >> testInstanceValueWithSize [

	self refuse: 'instance_value_with_size' at: #( '/instances/foo/size' )
]

{ #category : 'tests' }
KSOfficialRefusalTest >> testInstanceValueWithType [

	self refuse: 'instance_value_with_type' at: #( '/instances/foo/type' )
]

{ #category : 'tests' }
KSOfficialRefusalTest >> testIoOnBytes [

	self refuse: 'io_on_bytes' at: #( '/instances/one_in_foo/io' )
]

{ #category : 'tests' }
KSOfficialRefusalTest >> testManyTypeValidator [

	self refuse: 'many_type_validator' at: #( '/seq/0/if' '/seq/2/if' )
]

{ #category : 'tests' }
KSOfficialRefusalTest >> testMetaBadBitEndian [

	self refuse: 'meta_bad_bit_endian' at: #( '/meta/bit-endian' )
]

{ #category : 'tests' }
KSOfficialRefusalTest >> testMetaBadEndian [

	self refuse: 'meta_bad_endian' at: #( '/meta/endian' )
]

{ #category : 'tests' }
KSOfficialRefusalTest >> testMetaBadEndianCases [

	self refuse: 'meta_bad_endian_cases' at: #( '/meta/endian/cases/1' )
]

{ #category : 'tests' }
KSOfficialRefusalTest >> testMetaBadId [

	self refuse: 'meta_bad_id' at: #( '/meta/id' )
]

{ #category : 'tests' }
KSOfficialRefusalTest >> testMetaBadId2 [

	self refuse: 'meta_bad_id2' at: #( '/meta/id' )
]

{ #category : 'tests' }
KSOfficialRefusalTest >> testMetaBadId3 [

	self refuse: 'meta_bad_id3' at: #( '/meta/id' )
]

{ #category : 'tests' }
KSOfficialRefusalTest >> testMetaBadKey [

	self refuse: 'meta_bad_key' at: #( '/meta/foo' )
]

{ #category : 'tests' }
KSOfficialRefusalTest >> testMetaBadKsVersion [

	self refuse: 'meta_bad_ks_version' at: #( '/meta/ks-version' )
]

{ #category : 'tests' }
KSOfficialRefusalTest >> testMetaHighKsVersion [

	self refuse: 'meta_high_ks_version' at: #( '/meta/ks-version' )
]

{ #category : 'tests' }
KSOfficialRefusalTest >> testMetaImportsAbsUnknown [

	self refuse: 'meta_imports_abs_unknown' at: #( '/meta/imports/0' )
]

{ #category : 'tests' }
KSOfficialRefusalTest >> testMetaImportsNull [

	self refuse: 'meta_imports_null' at: #( '/meta/imports' )
]

{ #category : 'tests' }
KSOfficialRefusalTest >> testMetaImportsRel2 [

	self refuse: 'meta_imports_rel2' at: #( '/meta/imports/0' )
]

{ #category : 'tests' }
KSOfficialRefusalTest >> testMetaImportsRelUnknown [

	self refuse: 'meta_imports_rel_unknown' at: #( '/meta/imports/0' )
]

{ #category : 'tests' }
KSOfficialRefusalTest >> testMetaLowKsVersion [

	self refuse: 'meta_low_ks_version' at: #( '/meta/ks-version' )
]

{ #category : 'tests' }
KSOfficialRefusalTest >> testMetaNoId [

	self refuse: 'meta_no_id' at: #( '/meta' )
]

{ #category : 'tests' }
KSOfficialRefusalTest >> testMetaNotMap [

	self refuse: 'meta_not_map' at: #( '/meta' )
]

{ #category : 'tests' }
KSOfficialRefusalTest >> testNavParentMulti [

	self refuse: 'nav_parent_multi' at: #( '/types/common/seq/0/size' )
]

{ #category : 'tests' }
KSOfficialRefusalTest >> testNavParentMultiOneUnused [

	self refuse: 'nav_parent_multi_one_unused' at: #( '/types/common/seq/0/size' )
]

{ #category : 'tests' }
KSOfficialRefusalTest >> testNavParentUnused [

	self refuse: 'nav_parent_unused' at: #( '/types/common/seq/0/size' )
]

{ #category : 'tests' }
KSOfficialRefusalTest >> testNavParentUnusedImport [

	self refuse: 'nav_parent_unused_import' at: #( '/types/common/seq/0/size' )
]

{ #category : 'tests' }
KSOfficialRefusalTest >> testParamsBadId [

	self refuse: 'params_bad_id' at: #( '/params/0/id' )
]

{ #category : 'tests' }
KSOfficialRefusalTest >> testParamsCallBadTypeSubtypeImport [

	self refuse: 'params_call_bad_type_subtype_import' at: #( '/seq/0/type' )
]

{ #category : 'tests' }
KSOfficialRefusalTest >> testParamsCallBadTypeSubtypeLocal [

	self refuse: 'params_call_bad_type_subtype_local' at: #( '/seq/0/type' )
]

{ #category : 'tests' }
KSOfficialRefusalTest >> testParamsCallBadTypeTopImport [

	self refuse: 'params_call_bad_type_top_import' at: #( '/seq/0/type' )
]

{ #category : 'tests' }
KSOfficialRefusalTest >> testParamsCallBadTypeTopLocal [

	self refuse: 'params_call_bad_type_top_local' at: #( '/seq/0/type' )
]

{ #category : 'tests' }
KSOfficialRefusalTest >> testParamsCallMalformed [

	self refuse: 'params_call_malformed' at: #( '/seq/0/type' )
]

{ #category : 'tests' }
KSOfficialRefusalTest >> testParamsCallTooManySubtypeImport [

	self refuse: 'params_call_too_many_subtype_import' at: #( '/seq/0/type' )
]

{ #category : 'tests' }
KSOfficialRefusalTest >> testParamsCallTooManySubtypeLocal [

	self refuse: 'params_call_too_many_subtype_local' at: #( '/seq/0/type' )
]

{ #category : 'tests' }
KSOfficialRefusalTest >> testParamsCallTooManyTopImport [

	self refuse: 'params_call_too_many_top_import' at: #( '/seq/0/type' )
]

{ #category : 'tests' }
KSOfficialRefusalTest >> testParamsCallTooManyTopLocal [

	self refuse: 'params_call_too_many_top_local' at: #( '/seq/0/type' )
]

{ #category : 'tests' }
KSOfficialRefusalTest >> testParamsDefTypeUnknown [

	self refuse: 'params_def_type_unknown' at: #( '/params/0/type' )
]

{ #category : 'tests' }
KSOfficialRefusalTest >> testRepeatBad [

	self refuse: 'repeat_bad' at: #( '/seq/0/repeat' )
]

{ #category : 'tests' }
KSOfficialRefusalTest >> testRepeatIncompatible1 [

	self refuse: 'repeat_incompatible1' at: #( '/seq/0/repeat-until' )
]

{ #category : 'tests' }
KSOfficialRefusalTest >> testRepeatIncompatible2 [

	self refuse: 'repeat_incompatible2' at: #( '/seq/0/repeat' )
]

{ #category : 'tests' }
KSOfficialRefusalTest >> testRepeatIncompatible3 [

	self refuse: 'repeat_incompatible3' at: #( '/seq/0/repeat-expr' )
]

{ #category : 'tests' }
KSOfficialRefusalTest >> testRepeatWoExpr [

	self refuse: 'repeat_wo_expr' at: #( '/seq/0/repeat' )
]

{ #category : 'tests' }
KSOfficialRefusalTest >> testRepeatWoRepeat [

	self refuse: 'repeat_wo_repeat' at: #( '/seq/0/repeat-until' )
]

{ #category : 'tests' }
KSOfficialRefusalTest >> testRepeatWoUntil [

	self refuse: 'repeat_wo_until' at: #( '/seq/0/repeat' )
]

{ #category : 'tests' }
KSOfficialRefusalTest >> testSeqNotArray [

	self refuse: 'seq_not_array' at: #( '/seq' )
]

{ #category : 'tests' }
KSOfficialRefusalTest >> testStyleBadLenInstPos [

	self warn: 'style_bad_len_inst_pos' at: #( '/instances/size_of_foo' )
]

{ #category : 'tests' }
KSOfficialRefusalTest >> testStyleBadLenInstValue [

	self warn: 'style_bad_len_inst_value' at: #( '/instances/size_of_foo' )
]

{ #category : 'tests' }
KSOfficialRefusalTest >> testStyleBadLenSeq [

	self warn: 'style_bad_len_seq' at: #( '/seq/0/id' )
]

{ #category : 'tests' }
KSOfficialRefusalTest >> testStyleBadNumInstPos [

	self warn: 'style_bad_num_inst_pos' at: #( '/instances/size_of_foo' )
]

{ #category : 'tests' }
KSOfficialRefusalTest >> testStyleBadNumInstValue [

	self warn: 'style_bad_num_inst_value' at: #( '/instances/size_of_foo' )
]

{ #category : 'tests' }
KSOfficialRefusalTest >> testStyleBadNumSeq [

	self warn: 'style_bad_num_seq' at: #( '/seq/0/id' )
]

{ #category : 'tests' }
KSOfficialRefusalTest >> testSwitchCasesArray [

	self refuse: 'switch_cases_array' at: #( '/seq/0/type/cases' )
]

{ #category : 'tests' }
KSOfficialRefusalTest >> testSwitchCasesInvalid [

	self refuse: 'switch_cases_invalid' at: #( '/seq/0/type/cases' )
]

{ #category : 'tests' }
KSOfficialRefusalTest >> testSwitchCasesMalformedQuoting2 [

	self refuse: 'switch_cases_malformed_quoting2' at: #( '/seq/1/type/cases/AHEM' )
]

{ #category : 'tests' }
KSOfficialRefusalTest >> testSwitchInvalidKey [

	self refuse: 'switch_invalid_key' at: #( '/seq/0/type/bar' )
]

{ #category : 'tests' }
KSOfficialRefusalTest >> testSwitchNoCases [

	self refuse: 'switch_no_cases' at: #( '/seq/0/type' )
]

{ #category : 'tests' }
KSOfficialRefusalTest >> testSwitchNoSwitchOn [

	self refuse: 'switch_no_switch_on' at: #( '/seq/0/type' )
]

{ #category : 'tests' }
KSOfficialRefusalTest >> testTopEmpty [

	self refuse: 'top_empty' at: #( '/' )
]

{ #category : 'tests' }
KSOfficialRefusalTest >> testTopNum [

	self refuse: 'top_num' at: #( '/' )
]

{ #category : 'tests' }
KSOfficialRefusalTest >> testTopStr [

	self refuse: 'top_str' at: #( '/' )
]

{ #category : 'tests' }
KSOfficialRefusalTest >> testTypeInvalid [

	self refuse: 'type_invalid' at: #( '/seq/0/type' )
]

{ #category : 'tests' }
KSOfficialRefusalTest >> testTypeNameBad [

	self refuse: 'type_name_bad' at: #( '/types/2foo' )
]

{ #category : 'tests' }
KSOfficialRefusalTest >> testTypeUnknown [

	self refuse: 'type_unknown' at: #( '/seq/0/type' )
]

{ #category : 'tests' }
KSOfficialRefusalTest >> testTypeUnknownMany [

	self refuse: 'type_unknown_many' at: #( '/seq/0/type' '/seq/1/type' '/seq/2/enum' )
]

{ #category : 'tests' }
KSOfficialRefusalTest >> testTypeUnknownSwitch [

	self refuse: 'type_unknown_switch' at: #( '/seq/0/type/cases/42' )
]

{ #category : 'tests' }
KSOfficialRefusalTest >> testYaml1 [

	self refuse: 'yaml_1' at: #( '6:8' )
]

{ #category : 'tests' }
KSOfficialRefusalTest >> testYamlDupKeys [

	self refuse: 'yaml_dup_keys' at: #( '9:1' )
]
