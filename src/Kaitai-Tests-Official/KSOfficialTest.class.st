"
I hold the official tests of Kaitai Struct. My methods are made by KSOfficialTestGenerator: do not edit them, generate them again.

They come from https://github.com/kaitai-io/kaitai_struct_tests, commit 8c9dc3dca19b865ab2be69e26decebd7cb693be1, copyright 2019 Kaitai Project, under the MIT licence. The file NOTICE has its text.

My subclasses run every test, each with its own way to read a file.
"
Class {
	#name : 'KSOfficialTest',
	#superclass : 'KSOfficialCase',
	#category : 'Kaitai-Tests-Official',
	#package : 'Kaitai-Tests-Official'
}

{ #category : 'testing' }
KSOfficialTest class >> isAbstract [

	^ self == KSOfficialTest
]

{ #category : 'tests' }
KSOfficialTest >> testBcdUserTypeBe [

	self read: 'bcd_user_type_be' from: 'bcd_user_type_be.bin'.
	self value: 'ltr.as_int' is: '12345678'.
	self value: 'ltr.as_str' is: '"12345678"'.
	self value: 'rtl.as_int' is: '87654321'.
	self value: 'rtl.as_str' is: '"87654321"'.
	self value: 'leading_zero_ltr.as_int' is: '123456'.
	self value: 'leading_zero_ltr.as_str' is: '"00123456"'
]

{ #category : 'tests' }
KSOfficialTest >> testBcdUserTypeLe [

	self read: 'bcd_user_type_le' from: 'bcd_user_type_le.bin'.
	self value: 'ltr.as_int' is: '12345678'.
	self value: 'ltr.as_str' is: '"12345678"'.
	self value: 'rtl.as_int' is: '87654321'.
	self value: 'rtl.as_str' is: '"87654321"'.
	self value: 'leading_zero_ltr.as_int' is: '123456'.
	self value: 'leading_zero_ltr.as_str' is: '"00123456"'
]

{ #category : 'tests' }
KSOfficialTest >> testBitsByteAligned [

	self read: 'bits_byte_aligned' from: 'fixed_struct.bin'.
	self value: 'one' is: '20'.
	self value: 'byte_1' is: '65'.
	self value: 'two' is: '2'.
	self value: 'three' is: 'false'.
	self value: 'byte_2' is: '[0x4b]'.
	self value: 'four' is: '2892'.
	self value: 'byte_3.inner' is: '524282'.
	self value: 'full_byte' is: '65'.
	self value: 'byte_4' is: '67'.
	self value: 'five' is: '1231701'.
	self value: 'bytes_term' is: '[0x2d, 0x44, 0x45]'.
	self value: 'six' is: '70'
]

{ #category : 'tests' }
KSOfficialTest >> testBitsByteAlignedEofBe [

	self read: 'bits_byte_aligned_eof_be' from: 'bcd_user_type_be.bin'.
	self value: 'prebuf' is: '[0x12, 0x34, 0x56, 0x78, 0x12, 0x34, 0x56, 0x78]'.
	self value: 'bits' is: '596523'
]

{ #category : 'tests' }
KSOfficialTest >> testBitsByteAlignedEofLe [

	self read: 'bits_byte_aligned_eof_le' from: 'bcd_user_type_be.bin'.
	self value: 'prebuf' is: '[0x12, 0x34, 0x56, 0x78, 0x12, 0x34, 0x56, 0x78]'.
	self value: 'bits' is: '1446253056'
]

{ #category : 'tests' }
KSOfficialTest >> testBitsEnum [

	self read: 'bits_enum' from: 'fixed_struct.bin'.
	self value: 'one' is: 'bits_enum::animal::platypus'.
	self value: 'two' is: 'bits_enum::animal::horse'.
	self value: 'three' is: 'bits_enum::animal::cat'
]

{ #category : 'tests' }
KSOfficialTest >> testBitsSeqEndianCombo [

	self read: 'bits_seq_endian_combo' from: 'process_xor_4.bin'.
	self value: 'be1' is: '59'.
	self value: 'be2' is: '187'.
	self value: 'le3' is: '163'.
	self value: 'be4' is: '20'.
	self value: 'le5' is: '10'.
	self value: 'le6' is: '36'.
	self value: 'le7' is: '26'.
	self value: 'be8' is: 'true'
]

{ #category : 'tests' }
KSOfficialTest >> testBitsShiftByB32Le [

	self read: 'bits_shift_by_b32_le' from: 'bits_shift_by_b32_le.bin'.
	self value: 'a' is: '4294967295'.
	self value: 'b' is: '0'
]

{ #category : 'tests' }
KSOfficialTest >> testBitsShiftByB64Le [

	self read: 'bits_shift_by_b64_le' from: 'bits_shift_by_b64_le.bin'.
	self value: 'a' is: '18446744073709551615'.
	self value: 'b' is: '0'
]

{ #category : 'tests' }
KSOfficialTest >> testBitsSignedResB32Be [

	self read: 'bits_signed_res_b32_be' from: 'bits_shift_by_b32_le.bin'.
	self value: 'a' is: '4294967295'
]

{ #category : 'tests' }
KSOfficialTest >> testBitsSignedResB32Le [

	self read: 'bits_signed_res_b32_le' from: 'bits_shift_by_b32_le.bin'.
	self value: 'a' is: '4294967295'
]

{ #category : 'tests' }
KSOfficialTest >> testBitsSignedShiftB32Le [

	self read: 'bits_signed_shift_b32_le' from: 'bits_signed_shift_b32_le.bin'.
	self value: 'a' is: '0'.
	self value: 'b' is: '255'
]

{ #category : 'tests' }
KSOfficialTest >> testBitsSignedShiftB64Le [

	self read: 'bits_signed_shift_b64_le' from: 'bits_signed_shift_b64_le.bin'.
	self value: 'a' is: '0'.
	self value: 'b' is: '255'
]

{ #category : 'tests' }
KSOfficialTest >> testBitsSimple [

	self read: 'bits_simple' from: 'fixed_struct.bin'.
	self value: 'byte_1' is: '80'.
	self value: 'byte_2' is: '65'.
	self value: 'bits_a' is: 'false'.
	self value: 'bits_b' is: '4'.
	self value: 'bits_c' is: '3'.
	self value: 'large_bits_1' is: '300'.
	self value: 'spacer' is: '5'.
	self value: 'large_bits_2' is: '1329'.
	self value: 'normal_s2' is: '-1'.
	self value: 'byte_8_9_10' is: '5259587'.
	self value: 'byte_11_to_14' is: '1261262125'.
	self value: 'byte_15_to_19' is: '293220057087'.
	self value: 'byte_20_to_27' is: '18446744073709551615'.
	self value: 'test_if_b1' is: '123'
]

{ #category : 'tests' }
KSOfficialTest >> testBitsSimpleLe [

	self read: 'bits_simple_le' from: 'fixed_struct.bin'.
	self value: 'byte_1' is: '80'.
	self value: 'byte_2' is: '65'.
	self value: 'bits_a' is: 'true'.
	self value: 'bits_b' is: '1'.
	self value: 'bits_c' is: '4'.
	self value: 'large_bits_1' is: '331'.
	self value: 'spacer' is: '3'.
	self value: 'large_bits_2' is: '393'.
	self value: 'normal_s2' is: '-1'.
	self value: 'byte_8_9_10' is: '4407632'.
	self value: 'byte_11_to_14' is: '760556875'.
	self value: 'byte_15_to_19' is: '1099499455812'.
	self value: 'byte_20_to_27' is: '18446744073709551615'.
	self value: 'test_if_b1' is: '123'
]

{ #category : 'tests' }
KSOfficialTest >> testBitsUnalignedB32Be [

	self read: 'bits_unaligned_b32_be' from: 'process_xor_4.bin'.
	self value: 'a' is: 'true'.
	self value: 'b' is: '3648472617'.
	self value: 'c' is: '10'
]

{ #category : 'tests' }
KSOfficialTest >> testBitsUnalignedB32Le [

	self read: 'bits_unaligned_b32_le' from: 'process_xor_4.bin'.
	self value: 'a' is: 'false'.
	self value: 'b' is: '173137398'.
	self value: 'c' is: '69'
]

{ #category : 'tests' }
KSOfficialTest >> testBitsUnalignedB64Be [

	self read: 'bits_unaligned_b64_be' from: 'process_xor_4.bin'.
	self value: 'a' is: 'true'.
	self value: 'b' is: '15670070570729969769'.
	self value: 'c' is: '14'
]

{ #category : 'tests' }
KSOfficialTest >> testBitsUnalignedB64Le [

	self read: 'bits_unaligned_b64_le' from: 'process_xor_4.bin'.
	self value: 'a' is: 'false'.
	self value: 'b' is: '1902324737369038326'.
	self value: 'c' is: '71'
]

{ #category : 'tests' }
KSOfficialTest >> testBufferedStruct [

	self read: 'buffered_struct' from: 'buffered_struct.bin'.
	self value: 'len1' is: '16'.
	self value: 'block1.number1' is: '66'.
	self value: 'block1.number2' is: '67'.
	self value: 'len2' is: '8'.
	self value: 'block2.number1' is: '68'.
	self value: 'block2.number2' is: '69'.
	self value: 'finisher' is: '238'
]

{ #category : 'tests' }
KSOfficialTest >> testBytesEosPadTerm [

	self read: 'bytes_eos_pad_term' from: 'str_pad_term.bin'.
	self value: 'str_pad.value' is: '[0x73, 0x74, 0x72, 0x31]'.
	self value: 'str_term.value' is: '[0x73, 0x74, 0x72, 0x32, 0x66, 0x6f, 0x6f]'.
	self value: 'str_term_and_pad.value' is: '[0x73, 0x74, 0x72, 0x2b, 0x2b, 0x2b, 0x33, 0x62, 0x61, 0x72, 0x2b, 0x2b, 0x2b]'.
	self value: 'str_term_include.value' is: '[0x73, 0x74, 0x72, 0x34, 0x62, 0x61, 0x7a, 0x40]'
]

{ #category : 'tests' }
KSOfficialTest >> testBytesPadTerm [

	self read: 'bytes_pad_term' from: 'str_pad_term.bin'.
	self value: 'str_pad' is: '[0x73, 0x74, 0x72, 0x31]'.
	self value: 'str_term' is: '[0x73, 0x74, 0x72, 0x32, 0x66, 0x6f, 0x6f]'.
	self value: 'str_term_and_pad' is: '[0x73, 0x74, 0x72, 0x2b, 0x2b, 0x2b, 0x33, 0x62, 0x61, 0x72, 0x2b, 0x2b, 0x2b]'.
	self value: 'str_term_include' is: '[0x73, 0x74, 0x72, 0x34, 0x62, 0x61, 0x7a, 0x40]'
]

{ #category : 'tests' }
KSOfficialTest >> testBytesPadTermEmpty [

	self read: 'bytes_pad_term_empty' from: 'str_pad_term_empty.bin'.
	self value: 'str_pad' is: '[].as<bytes>'.
	self value: 'str_term' is: '[].as<bytes>'.
	self value: 'str_term_and_pad' is: '[].as<bytes>'.
	self value: 'str_term_include' is: '[0x40]'
]

{ #category : 'tests' }
KSOfficialTest >> testBytesPadTermEqual [

	self read: 'bytes_pad_term_equal' from: 'str_pad_term.bin'.
	self value: 's1' is: '[0x73, 0x74, 0x72, 0x31]'.
	self value: 's2' is: '[0x73, 0x74, 0x72, 0x32, 0x66, 0x6f, 0x6f, 0x40]'.
	self value: 's3' is: '[0x73, 0x74, 0x72]'.
	self value: 's4' is: '[0x73, 0x74, 0x72, 0x34, 0x62, 0x61, 0x7a, 0x40, 0x2e]'
]

{ #category : 'tests' }
KSOfficialTest >> testBytesPadTermRoundtrip [

	self read: 'bytes_pad_term_roundtrip' from: 'str_pad_term.bin'.
	self value: 'str_pad' is: '[0x73, 0x74, 0x72, 0x31]'.
	self value: 'str_term' is: '[0x73, 0x74, 0x72, 0x32, 0x66, 0x6f, 0x6f]'.
	self value: 'str_term_and_pad' is: '[0x73, 0x74, 0x72, 0x2b, 0x2b, 0x2b, 0x33, 0x62, 0x61, 0x72, 0x2b, 0x2b, 0x2b]'.
	self value: 'str_term_include' is: '[0x73, 0x74, 0x72, 0x34, 0x62, 0x61, 0x7a, 0x40]'
]

{ #category : 'tests' }
KSOfficialTest >> testBytesPadTermZeroSize [

	self read: 'bytes_pad_term_zero_size' from: 'enum_negative.bin'.
	self value: 'str_pad' is: '[].as<bytes>'.
	self value: 'str_term' is: '[].as<bytes>'.
	self value: 'str_term_and_pad' is: '[].as<bytes>'.
	self value: 'str_term_include' is: '[].as<bytes>'
]

{ #category : 'tests' }
KSOfficialTest >> testCastNested [

	self read: 'cast_nested' from: 'switch_opcodes.bin'.
	self value: 'opcodes_0_str.value' is: '"foobar"'.
	self value: 'opcodes_0_str_value' is: '"foobar"'.
	self value: 'opcodes_1_int.value' is: '66'.
	self value: 'opcodes_1_int_value' is: '66'
]

{ #category : 'tests' }
KSOfficialTest >> testCastToImported [

	self load: 'cast_to_imported'
]

{ #category : 'tests' }
KSOfficialTest >> testCastToImported2 [

	self load: 'cast_to_imported2'
]

{ #category : 'tests' }
KSOfficialTest >> testCastToTop [

	self read: 'cast_to_top' from: 'fixed_struct.bin'.
	self value: 'code' is: '80'.
	self value: 'header.code' is: '65'.
	self value: 'header_casted.code' is: '65'
]

{ #category : 'tests' }
KSOfficialTest >> testCombineBool [

	self read: 'combine_bool' from: 'enum_negative.bin'.
	self value: 'bool_bit' is: 'true'.
	self value: 'bool_calc_bit' is: 'false'
]

{ #category : 'tests' }
KSOfficialTest >> testCombineBytes [

	self read: 'combine_bytes' from: 'term_strz.bin'.
	self value: 'bytes_term' is: '[0x66, 0x6f, 0x6f]'.
	self value: 'bytes_limit' is: '[0x62, 0x61, 0x72, 0x7c]'.
	self value: 'bytes_eos' is: '[0x62, 0x61, 0x7a, 0x40]'.
	self value: 'bytes_calc' is: '[0x52, 0x6e, 0x44]'.
	self value: 'term_or_limit' is: '[0x66, 0x6f, 0x6f]'.
	self value: 'term_or_eos' is: '[0x62, 0x61, 0x7a, 0x40]'.
	self value: 'term_or_calc' is: '[0x66, 0x6f, 0x6f]'.
	self value: 'limit_or_eos' is: '[0x62, 0x61, 0x72, 0x7c]'.
	self value: 'limit_or_calc' is: '[0x52, 0x6e, 0x44]'.
	self value: 'eos_or_calc' is: '[0x62, 0x61, 0x7a, 0x40]'
]

{ #category : 'tests' }
KSOfficialTest >> testCombineEnum [

	self read: 'combine_enum' from: 'enum_0.bin'.
	self value: 'enum_u4' is: 'combine_enum::animal::pig'.
	self value: 'enum_u2' is: 'combine_enum::animal::horse'.
	self value: 'enum_u4_u2' is: 'combine_enum::animal::horse'
]

{ #category : 'tests' }
KSOfficialTest >> testCombineStr [

	self read: 'combine_str' from: 'term_strz.bin'.
	self value: 'str_term' is: '"foo"'.
	self value: 'str_limit' is: '"bar|"'.
	self value: 'str_eos' is: '"baz@"'.
	self value: 'str_calc' is: '"bar"'.
	self value: 'str_calc_bytes' is: '"baz"'.
	self value: 'term_or_limit' is: '"foo"'.
	self value: 'term_or_eos' is: '"baz@"'.
	self value: 'term_or_calc' is: '"foo"'.
	self value: 'term_or_calc_bytes' is: '"baz"'.
	self value: 'limit_or_eos' is: '"bar|"'.
	self value: 'limit_or_calc' is: '"bar"'.
	self value: 'limit_or_calc_bytes' is: '"bar|"'.
	self value: 'eos_or_calc' is: '"bar"'.
	self value: 'eos_or_calc_bytes' is: '"baz@"'.
	self value: 'calc_or_calc_bytes' is: '"baz"'
]

{ #category : 'tests' }
KSOfficialTest >> testDebug0 [

	self read: 'debug_0' from: 'fixed_struct.bin'.
	self value: 'one' is: '80'.
	self value: 'array_of_ints.size' is: '3'.
	self value: 'array_of_ints[0]' is: '65'.
	self value: 'array_of_ints[1]' is: '67'.
	self value: 'array_of_ints[2]' is: '75'
]

{ #category : 'tests' }
KSOfficialTest >> testDebugArrayUser [

	self read: 'debug_array_user' from: 'fixed_struct.bin'.
	self value: 'one_cat.meow' is: '80'.
	self value: 'array_of_cats.size' is: '3'.
	self value: 'array_of_cats[0].meow' is: '65'.
	self value: 'array_of_cats[1].meow' is: '67'.
	self value: 'array_of_cats[2].meow' is: '75'
]

{ #category : 'tests' }
KSOfficialTest >> testDebugArrayUserCurrentExcluded [

	self read: 'debug_array_user_current_excluded' from: 'term_strz.bin'.
	self value: 'array_of_cats[0].meow' is: '[0x66, 0x6f, 0x6f]'.
	self value: 'array_of_cats[1].meow' is: '[0x7c, 0x62]'.
	self value: 'array_of_cats[2].meow' is: '[0x61]'
]

{ #category : 'tests' }
KSOfficialTest >> testDebugArrayUserEofException [

	self readPart: 'debug_array_user_eof_exception' from: 'nav_parent_codes.bin' failsWith: KSEndOfStreamError.
	self value: 'one_cat.meow' is: '3'.
	self value: 'one_cat.chirp' is: '73'.
	self value: 'array_of_cats.size' is: '3'.
	self value: 'array_of_cats[0].meow' is: '49'.
	self value: 'array_of_cats[0].chirp' is: '50'.
	self value: 'array_of_cats[1].meow' is: '51'.
	self value: 'array_of_cats[1].chirp' is: '66'.
	self value: 'array_of_cats[2].meow' is: '98'
]

{ #category : 'tests' }
KSOfficialTest >> testDebugEnumName [

	self read: 'debug_enum_name' from: 'fixed_struct.bin'.
	self value: 'one' is: 'debug_enum_name::test_enum1::enum_value_80'.
	self value: 'array_of_ints[0]' is: 'debug_enum_name::test_enum2::enum_value_65'.
	self value: 'test_type.field1' is: 'debug_enum_name::test_subtype::inner_enum1::enum_value_67'.
	self value: 'test_type.instance_field' is: 'debug_enum_name::test_subtype::inner_enum2::enum_value_11'
]

{ #category : 'tests' }
KSOfficialTest >> testDebugSwitchUser [

	self read: 'debug_switch_user' from: 'nav_parent_switch.bin'.
	self value: 'code' is: '1'.
	self value: 'data.as<debug_switch_user::one>.val' is: '-190'
]

{ #category : 'tests' }
KSOfficialTest >> testDefaultBigEndian [

	self read: 'default_big_endian' from: 'enum_0.bin'.
	self value: 'one' is: '117440512'
]

{ #category : 'tests' }
KSOfficialTest >> testDefaultBitEndianMod [

	self read: 'default_bit_endian_mod' from: 'fixed_struct.bin'.
	self value: 'main.one' is: '336'.
	self value: 'main.two' is: '8608'.
	self value: 'main.nest.two' is: '11595'.
	self value: 'main.nest_be.two' is: '12799'
]

{ #category : 'tests' }
KSOfficialTest >> testDefaultEndianExprException [

	self read: 'default_endian_expr_exception' from: 'endian_expr.bin' failsWith: KSUndecidedEndiannessError
]

{ #category : 'tests' }
KSOfficialTest >> testDefaultEndianExprInherited [

	self read: 'default_endian_expr_inherited' from: 'endian_expr.bin'.
	self value: 'docs[0].indicator' is: '[0x49, 0x49]'.
	self value: 'docs[0].main.insides.some_int' is: '66'.
	self value: 'docs[0].main.insides.more.some_int1' is: '16896'.
	self value: 'docs[0].main.insides.more.some_int2' is: '66'.
	self value: 'docs[0].main.insides.more.some_inst' is: '66'.
	self value: 'docs[1].indicator' is: '[0x4d, 0x4d]'.
	self value: 'docs[1].main.insides.some_int' is: '66'.
	self value: 'docs[1].main.insides.more.some_int1' is: '66'.
	self value: 'docs[1].main.insides.more.some_int2' is: '16896'.
	self value: 'docs[1].main.insides.more.some_inst' is: '1107296256'.
	self value: 'docs[2].indicator' is: '[0x58, 0x58]'.
	self value: 'docs[2].main.insides.some_int' is: '66'.
	self value: 'docs[2].main.insides.more.some_int1' is: '66'.
	self value: 'docs[2].main.insides.more.some_int2' is: '16896'.
	self value: 'docs[2].main.insides.more.some_inst' is: '1107296256'
]

{ #category : 'tests' }
KSOfficialTest >> testDefaultEndianExprIsBe [

	self read: 'default_endian_expr_is_be' from: 'endian_expr.bin'.
	self value: 'docs[0].indicator' is: '[0x49, 0x49]'.
	self value: 'docs[0].main.some_int' is: '66'.
	self value: 'docs[0].main.some_int_be' is: '66'.
	self value: 'docs[0].main.some_int_le' is: '66'.
	self value: 'docs[0].main.inst_int' is: '66'.
	self value: 'docs[0].main.inst_sub.foo' is: '66'.
	self value: 'docs[1].indicator' is: '[0x4d, 0x4d]'.
	self value: 'docs[1].main.some_int' is: '66'.
	self value: 'docs[1].main.some_int_be' is: '66'.
	self value: 'docs[1].main.some_int_le' is: '66'.
	self value: 'docs[1].main.inst_int' is: '1107296256'.
	self value: 'docs[1].main.inst_sub.foo' is: '1107296256'.
	self value: 'docs[2].indicator' is: '[0x58, 0x58]'.
	self value: 'docs[2].main.some_int' is: '1107296256'.
	self value: 'docs[2].main.some_int_be' is: '66'.
	self value: 'docs[2].main.some_int_le' is: '66'.
	self value: 'docs[2].main.inst_int' is: '66'.
	self value: 'docs[2].main.inst_sub.foo' is: '66'
]

{ #category : 'tests' }
KSOfficialTest >> testDefaultEndianExprIsLe [

	self read: 'default_endian_expr_is_le' from: 'endian_expr.bin'.
	self value: 'docs[0].indicator' is: '[0x49, 0x49]'.
	self value: 'docs[0].main.some_int' is: '66'.
	self value: 'docs[0].main.some_int_be' is: '66'.
	self value: 'docs[0].main.some_int_le' is: '66'.
	self value: 'docs[1].indicator' is: '[0x4d, 0x4d]'.
	self value: 'docs[1].main.some_int' is: '66'.
	self value: 'docs[1].main.some_int_be' is: '66'.
	self value: 'docs[1].main.some_int_le' is: '66'.
	self value: 'docs[2].indicator' is: '[0x58, 0x58]'.
	self value: 'docs[2].main.some_int' is: '66'.
	self value: 'docs[2].main.some_int_be' is: '66'.
	self value: 'docs[2].main.some_int_le' is: '66'
]

{ #category : 'tests' }
KSOfficialTest >> testDefaultEndianMod [

	self read: 'default_endian_mod' from: 'fixed_struct.bin'.
	self value: 'main.one' is: '1262698832'.
	self value: 'main.nest.two' is: '-52947'.
	self value: 'main.nest_be.two' is: '1346454347'
]

{ #category : 'tests' }
KSOfficialTest >> testDocstrings [

	self read: 'docstrings' from: 'fixed_struct.bin'
]

{ #category : 'tests' }
KSOfficialTest >> testDocstringsDocref [

	self read: 'docstrings_docref' from: 'fixed_struct.bin'
]

{ #category : 'tests' }
KSOfficialTest >> testDocstringsDocrefMulti [

	self read: 'docstrings_docref_multi' from: 'fixed_struct.bin'
]

{ #category : 'tests' }
KSOfficialTest >> testEnum0 [

	self read: 'enum_0' from: 'enum_0.bin'.
	self value: 'pet_1' is: 'enum_0::animal::cat'.
	self value: 'pet_2' is: 'enum_0::animal::chicken'
]

{ #category : 'tests' }
KSOfficialTest >> testEnum1 [

	self read: 'enum_1' from: 'enum_0.bin'.
	self value: 'main.submain.pet_1' is: 'enum_1::main_obj::animal::cat'.
	self value: 'main.submain.pet_2' is: 'enum_1::main_obj::animal::chicken'
]

{ #category : 'tests' }
KSOfficialTest >> testEnumDeep [

	self read: 'enum_deep' from: 'enum_0.bin'.
	self value: 'pet_1' is: 'enum_deep::container1::animal::cat'.
	self value: 'pet_2' is: 'enum_deep::container1::container2::animal::hare'
]

{ #category : 'tests' }
KSOfficialTest >> testEnumDeepLiterals [

	self read: 'enum_deep_literals' from: 'enum_0.bin'.
	self value: 'is_pet_1_ok' is: 'true'.
	self value: 'is_pet_2_ok' is: 'true'
]

{ #category : 'tests' }
KSOfficialTest >> testEnumFancy [

	self read: 'enum_fancy' from: 'enum_0.bin'.
	self value: 'pet_1' is: 'enum_fancy::animal::cat'.
	self value: 'pet_2' is: 'enum_fancy::animal::chicken'
]

{ #category : 'tests' }
KSOfficialTest >> testEnumIf [

	self read: 'enum_if' from: 'if_struct.bin'.
	self value: 'op1.opcode' is: 'enum_if::opcodes::a_string'.
	self value: 'op1.arg_str.str' is: '"foo"'.
	self value: 'op2.opcode' is: 'enum_if::opcodes::a_tuple'.
	self value: 'op2.arg_tuple.num1' is: '66'.
	self value: 'op2.arg_tuple.num2' is: '67'.
	self value: 'op3.opcode' is: 'enum_if::opcodes::a_string'.
	self value: 'op3.arg_str.str' is: '"bar"'
]

{ #category : 'tests' }
KSOfficialTest >> testEnumImportLiterals [

	self read: 'enum_import_literals' from: 'enum_0.bin'.
	self value: 'pet_1_to_i' is: '7'.
	self value: 'pet_1_eq' is: 'true'.
	self value: 'pet_2' is: 'enum_deep::container1::container2::animal::hare'
]

{ #category : 'tests' }
KSOfficialTest >> testEnumImportSeq [

	self read: 'enum_import_seq' from: 'enum_0.bin'.
	self value: 'pet_1' is: 'enum_0::animal::cat'.
	self value: 'pet_2' is: 'enum_deep::container1::container2::animal::hare'
]

{ #category : 'tests' }
KSOfficialTest >> testEnumIntRangeS [

	self read: 'enum_int_range_s' from: 'enum_int_range_s.bin'.
	self value: 'f1' is: 'enum_int_range_s::constants::int_min'.
	self value: 'f2' is: 'enum_int_range_s::constants::zero'.
	self value: 'f3' is: 'enum_int_range_s::constants::int_max'
]

{ #category : 'tests' }
KSOfficialTest >> testEnumIntRangeU [

	self read: 'enum_int_range_u' from: 'enum_int_range_u.bin'.
	self value: 'f1' is: 'enum_int_range_u::constants::zero'.
	self value: 'f2' is: 'enum_int_range_u::constants::int_max'
]

{ #category : 'tests' }
KSOfficialTest >> testEnumInvalid [

	self read: 'enum_invalid' from: 'term_strz.bin'.
	self value: 'pet_1' is: 'enum_invalid::animal::dog'.
	self value: 'pet_2' is: '111'
]

{ #category : 'tests' }
KSOfficialTest >> testEnumLongRangeS [

	self read: 'enum_long_range_s' from: 'enum_long_range_s.bin'.
	self value: 'f1' is: 'enum_long_range_s::constants::long_min'.
	self value: 'f2' is: 'enum_long_range_s::constants::int_below_min'.
	self value: 'f3' is: 'enum_long_range_s::constants::int_min'.
	self value: 'f4' is: 'enum_long_range_s::constants::zero'.
	self value: 'f5' is: 'enum_long_range_s::constants::int_max'.
	self value: 'f6' is: 'enum_long_range_s::constants::int_over_max'.
	self value: 'f7' is: 'enum_long_range_s::constants::long_max'
]

{ #category : 'tests' }
KSOfficialTest >> testEnumLongRangeU [

	self read: 'enum_long_range_u' from: 'enum_long_range_u.bin'.
	self value: 'f1' is: 'enum_long_range_u::constants::zero'.
	self value: 'f2' is: 'enum_long_range_u::constants::int_max'.
	self value: 'f3' is: 'enum_long_range_u::constants::int_over_max'.
	self value: 'f4' is: 'enum_long_range_u::constants::long_max'
]

{ #category : 'tests' }
KSOfficialTest >> testEnumNegative [

	self read: 'enum_negative' from: 'enum_negative.bin'.
	self value: 'f1' is: 'enum_negative::constants::negative_one'.
	self value: 'f2' is: 'enum_negative::constants::positive_one'
]

{ #category : 'tests' }
KSOfficialTest >> testEnumOfValueInst [

	self read: 'enum_of_value_inst' from: 'enum_0.bin'.
	self value: 'pet_1' is: 'enum_of_value_inst::animal::cat'.
	self value: 'pet_2' is: 'enum_of_value_inst::animal::chicken'.
	self value: 'pet_3' is: 'enum_of_value_inst::animal::dog'.
	self value: 'pet_4' is: 'enum_of_value_inst::animal::dog'
]

{ #category : 'tests' }
KSOfficialTest >> testEnumToI [

	self read: 'enum_to_i' from: 'enum_0.bin'.
	self value: 'pet_1' is: 'enum_to_i::animal::cat'.
	self value: 'pet_2' is: 'enum_to_i::animal::chicken'.
	self value: 'pet_1_i' is: '7'.
	self value: 'pet_1_i_to_s' is: '"7"'.
	self value: 'pet_1_mod' is: '32775'.
	self value: 'one_lt_two' is: 'true'.
	self value: 'pet_1_eq_int' is: 'true'.
	self value: 'pet_2_eq_int' is: 'false'
]

{ #category : 'tests' }
KSOfficialTest >> testEnumToIClassBorder1 [

	self read: 'enum_to_i_class_border_1' from: 'enum_0.bin'.
	self value: 'pet_1' is: 'enum_to_i_class_border_1::animal::cat'.
	self value: 'pet_2' is: 'enum_to_i_class_border_1::animal::chicken'.
	self value: 'checker.is_dog' is: 'true'
]

{ #category : 'tests' }
KSOfficialTest >> testEnumToIClassBorder2 [

	self load: 'enum_to_i_class_border_2'
]

{ #category : 'tests' }
KSOfficialTest >> testEnumToIInvalid [

	self read: 'enum_to_i_invalid' from: 'term_strz.bin'.
	self value: 'pet_1' is: 'enum_to_i_invalid::animal::dog'.
	self value: 'pet_2' is: '111'.
	self value: 'pet_2_i' is: '111'.
	self value: 'pet_2_i_to_s' is: '"111"'.
	self value: 'pet_2_mod' is: '32879'.
	self value: 'one_lt_two' is: 'true'.
	self value: 'pet_2_eq_int_t' is: 'true'.
	self value: 'pet_2_eq_int_f' is: 'false'
]

{ #category : 'tests' }
KSOfficialTest >> testEofExceptionBitsBe [

	self read: 'eof_exception_bits_be' from: 'nav_parent_switch.bin' failsWith: KSEndOfStreamError
]

{ #category : 'tests' }
KSOfficialTest >> testEofExceptionBitsBe2 [

	self read: 'eof_exception_bits_be2' from: 'nav_parent_switch.bin' failsWith: KSEndOfStreamError
]

{ #category : 'tests' }
KSOfficialTest >> testEofExceptionBitsLe [

	self read: 'eof_exception_bits_le' from: 'nav_parent_switch.bin' failsWith: KSEndOfStreamError
]

{ #category : 'tests' }
KSOfficialTest >> testEofExceptionBitsLe2 [

	self read: 'eof_exception_bits_le2' from: 'nav_parent_switch.bin' failsWith: KSEndOfStreamError
]

{ #category : 'tests' }
KSOfficialTest >> testEofExceptionBytes [

	self read: 'eof_exception_bytes' from: 'term_strz.bin' failsWith: KSEndOfStreamError
]

{ #category : 'tests' }
KSOfficialTest >> testEofExceptionSized [

	self read: 'eof_exception_sized' from: 'term_strz.bin' failsWith: KSEndOfStreamError
]

{ #category : 'tests' }
KSOfficialTest >> testEofExceptionSwitchUser [

	self read: 'eof_exception_switch_user' from: 'enum_negative.bin' failsWith: KSEndOfStreamError
]

{ #category : 'tests' }
KSOfficialTest >> testEofExceptionU4 [

	self read: 'eof_exception_u4' from: 'term_strz.bin' failsWith: KSEndOfStreamError
]

{ #category : 'tests' }
KSOfficialTest >> testEosExceptionBytes [

	self read: 'eos_exception_bytes' from: 'term_strz.bin' failsWith: KSEndOfStreamError
]

{ #category : 'tests' }
KSOfficialTest >> testEosExceptionSized [

	self read: 'eos_exception_sized' from: 'term_strz.bin' failsWith: KSEndOfStreamError
]

{ #category : 'tests' }
KSOfficialTest >> testEosExceptionU4 [

	self read: 'eos_exception_u4' from: 'term_strz.bin' failsWith: KSEndOfStreamError
]

{ #category : 'tests' }
KSOfficialTest >> testExpr0 [

	self read: 'expr_0' from: 'str_encodings.bin'.
	self value: 'must_be_f7' is: '247'.
	self value: 'must_be_abc123' is: '"abc123"'
]

{ #category : 'tests' }
KSOfficialTest >> testExpr1 [

	self read: 'expr_1' from: 'str_encodings.bin'.
	self value: 'len_of_1' is: '10'.
	self value: 'len_of_1_mod' is: '8'.
	self value: 'str1' is: '"Some ASC"'.
	self value: 'str1_len' is: '8'
]

{ #category : 'tests' }
KSOfficialTest >> testExpr2 [

	self read: 'expr_2' from: 'str_encodings.bin'.
	self value: 'str1.len_orig' is: '10'.
	self value: 'str1.len_mod' is: '7'.
	self value: 'str1.str' is: '"Some AS"'.
	self value: 'str1_len' is: '7'.
	self value: 'str1_len_mod' is: '7'.
	self value: 'str1_byte1' is: '73'.
	self value: 'str1_avg' is: '73'.
	self value: 'str1_char5' is: '"e"'.
	self value: 'str1_tuple5.byte0' is: '101'.
	self value: 'str1_tuple5.byte0' is: '101'.
	self value: 'str1_tuple5.byte1' is: '32'.
	self value: 'str1_tuple5.byte2' is: '65'.
	self value: 'str1_tuple5.avg' is: '48'.
	self value: 'str2_tuple5.byte0' is: '101'.
	self value: 'str2_tuple5.byte1' is: '32'.
	self value: 'str2_tuple5.byte2' is: '65'.
	self value: 'str2_tuple5.avg' is: '48'
]

{ #category : 'tests' }
KSOfficialTest >> testExpr3 [

	self read: 'expr_3' from: 'fixed_struct.bin'.
	self value: 'one' is: '80'.
	self value: 'two' is: '"ACK"'.
	self value: 'three' is: '"@ACK"'.
	self value: 'four' is: '"_ACK_"'.
	self value: 'is_str_eq' is: 'true'.
	self value: 'is_str_ne' is: 'false'.
	self value: 'is_str_lt' is: 'true'.
	self value: 'is_str_gt' is: 'false'.
	self value: 'is_str_le' is: 'true'.
	self value: 'is_str_ge' is: 'false'.
	self value: 'is_str_lt2' is: 'true'.
	self value: 'test_not' is: 'true'
]

{ #category : 'tests' }
KSOfficialTest >> testExprArray [

	self read: 'expr_array' from: 'expr_array.bin'.
	self value: 'aint_size' is: '4'.
	self value: 'aint_first' is: '7657765'.
	self value: 'aint_last' is: '16272640'.
	self value: 'aint_min' is: '49185'.
	self value: 'aint_max' is: '1123362332'.
	self value: 'afloat_size' is: '3'.
	self value: 'afloat_first' is: '-2.6839530254859364e-121'.
	self value: 'afloat_last' is: '-1.1103359815095273e-175'.
	self value: 'afloat_min' is: '-8.754689149998834e288'.
	self value: 'afloat_max' is: '-1.1103359815095273e-175'.
	self value: 'astr_size' is: '3'.
	self value: 'astr_first' is: '"foo"'.
	self value: 'astr_last' is: '"baz"'.
	self value: 'astr_min' is: '"bar"'.
	self value: 'astr_max' is: '"foo"'
]

{ #category : 'tests' }
KSOfficialTest >> testExprBits [

	self read: 'expr_bits' from: 'switch_opcodes.bin'.
	self value: 'a' is: '2'.
	self value: 'enum_seq' is: 'expr_bits::items::foo'.
	self value: 'byte_size' is: '[0x66, 0x6f]'.
	self value: 'repeat_expr.size' is: '2'.
	self value: 'repeat_expr[0]' is: '111'.
	self value: 'repeat_expr[1]' is: '98'.
	self value: 'switch_on_type' is: '97'.
	self value: 'switch_on_endian.foo' is: '29184'.
	self value: 'enum_inst' is: 'expr_bits::items::bar'.
	self value: 'inst_pos' is: '111'
]

{ #category : 'tests' }
KSOfficialTest >> testExprBytesCmp [

	self read: 'expr_bytes_cmp' from: 'fixed_struct.bin'.
	self value: 'one' is: '[0x50]'.
	self value: 'two' is: '[0x41, 0x43, 0x4b]'.
	self value: 'is_eq' is: 'true'.
	self value: 'is_ne' is: 'false'.
	self value: 'is_lt' is: 'true'.
	self value: 'is_gt' is: 'false'.
	self value: 'is_le' is: 'true'.
	self value: 'is_ge' is: 'false'.
	self value: 'is_lt2' is: 'false'.
	self value: 'is_gt2' is: 'true'
]

{ #category : 'tests' }
KSOfficialTest >> testExprBytesNonLiteral [

	self read: 'expr_bytes_non_literal' from: 'enum_negative.bin'.
	self value: 'calc_bytes.size' is: '2'.
	self value: 'calc_bytes[0]' is: '255'.
	self value: 'calc_bytes[1]' is: '1'
]

{ #category : 'tests' }
KSOfficialTest >> testExprBytesOps [

	self read: 'expr_bytes_ops' from: 'nav_parent_switch.bin'.
	self value: 'one_size' is: '3'.
	self value: 'one_first' is: '1'.
	self value: 'one_mid' is: '66'.
	self value: 'one_last' is: '255'.
	self value: 'one_last.to_s' is: '"255"'.
	self value: 'one_min' is: '1'.
	self value: 'one_max' is: '255'.
	self value: 'one_max.to_s' is: '"255"'.
	self value: 'two_size' is: '3'.
	self value: 'two_first' is: '65'.
	self value: 'two_mid' is: '255'.
	self value: 'two_mid.to_s' is: '"255"'.
	self value: 'two_last' is: '75'.
	self value: 'two_min' is: '65'.
	self value: 'two_max' is: '255'.
	self value: 'two_max.to_s' is: '"255"'
]

{ #category : 'tests' }
KSOfficialTest >> testExprCalcArrayOps [

	self read: 'expr_calc_array_ops' from: 'fixed_struct.bin'.
	self value: 'int_array_size' is: '7'.
	self value: 'int_array_first' is: '10'.
	self value: 'int_array_mid' is: '25'.
	self value: 'int_array_last' is: '1000'.
	self value: 'int_array_min' is: '10'.
	self value: 'int_array_max' is: '1000'.
	self value: 'double_array_size' is: '5'.
	self value: 'double_array_first' is: '10.0'.
	self value: 'double_array_mid' is: '25.0'.
	self value: 'double_array_last' is: '3.14159'.
	self value: 'double_array_min' is: '3.14159'.
	self value: 'double_array_max' is: '100.0'.
	self value: 'str_array_size' is: '4'.
	self value: 'str_array_first' is: '"un"'.
	self value: 'str_array_mid' is: '"deux"'.
	self value: 'str_array_last' is: '"quatre"'.
	self value: 'str_array_min' is: '"deux"'.
	self value: 'str_array_max' is: '"un"'
]

{ #category : 'tests' }
KSOfficialTest >> testExprEnum [

	self read: 'expr_enum' from: 'term_strz.bin'.
	self value: 'const_dog' is: 'expr_enum::animal::dog'.
	self value: 'derived_boom' is: 'expr_enum::animal::boom'.
	self value: 'derived_dog' is: 'expr_enum::animal::dog'
]

{ #category : 'tests' }
KSOfficialTest >> testExprFstring0 [

	self read: 'expr_fstring_0' from: 'term_strz.bin'.
	self value: 'seq_str' is: '"foo|b"'.
	self value: 'seq_int' is: '97'.
	self value: 'empty' is: '""'.
	self value: 'literal' is: '"abc"'.
	self value: 'literal_with_escapes' is: '"abc\n\tt"'.
	self value: 'head_and_int_literal' is: '"abc=123"'.
	self value: 'head_and_str_literal' is: '"abc=foo"'.
	self value: 'head_and_int' is: '"abc=97"'.
	self value: 'head_and_str' is: '"abc=foo|b"'
]

{ #category : 'tests' }
KSOfficialTest >> testExprIfIntEq [

	self read: 'expr_if_int_eq' from: 'process_coerce_switch.bin'.
	self value: 'seq_eq_lit' is: 'true'.
	self value: 'seq_eq_calc' is: 'true'.
	self value: 'seq_eq_calc_if' is: 'true'.
	self value: 'seq_eq_seq_if' is: 'true'.
	self value: 'calc_eq_lit' is: 'true'.
	self value: 'calc_eq_calc_if' is: 'true'.
	self value: 'calc_eq_seq_if' is: 'true'.
	self value: 'calc_if_eq_lit' is: 'true'.
	self value: 'calc_if_eq_seq_if' is: 'true'.
	self value: 'seq_if_eq_lit' is: 'true'
]

{ #category : 'tests' }
KSOfficialTest >> testExprIfIntOps [

	self read: 'expr_if_int_ops' from: 'instance_io.bin'.
	self value: 'key' is: '3'.
	self value: 'bytes' is: '[0xfc, 0xfc, 0xfc, 0xfd, 0x09, 0x03, 0x03, 0x03]'.
	self value: 'bytes_sub_key' is: '253'.
	self value: 'items_sub_key' is: '-3'
]

{ #category : 'tests' }
KSOfficialTest >> testExprIntDiv [

	self read: 'expr_int_div' from: 'fixed_struct.bin'.
	self value: 'int_u' is: '1262698832'.
	self value: 'int_s' is: '-52947'.
	self value: 'div_pos_const' is: '756'.
	self value: 'div_neg_const' is: '-757'.
	self value: 'div_pos_seq' is: '97130679'.
	self value: 'div_neg_seq' is: '-4073'
]

{ #category : 'tests' }
KSOfficialTest >> testExprIoEof [

	self read: 'expr_io_eof' from: 'fixed_struct.bin'.
	self value: 'substream1.one' is: '1262698832'.
	self value: 'substream1.two' is: 'null'.
	self value: 'substream2.one' is: '4294914349'.
	self value: 'substream2.two' is: '1262698832'
]

{ #category : 'tests' }
KSOfficialTest >> testExprIoEofBits [

	self read: 'expr_io_eof_bits' from: 'nav_parent_switch.bin'.
	self value: 'foo' is: '5167'.
	self value: 'bar' is: '15'.
	self value: 'baz' is: 'null'.
	self value: 'align' is: '[].as<bytes>'.
	self value: 'qux' is: 'null'
]

{ #category : 'tests' }
KSOfficialTest >> testExprIoPos [

	self read: 'expr_io_pos' from: 'expr_io_pos.bin'.
	self value: 'substream1.my_str' is: '"CURIOSITY"'.
	self value: 'substream1.body' is: '[0x11, 0x22, 0x33, 0x44]'.
	self value: 'substream1.number' is: '66'.
	self value: 'substream2.my_str' is: '"KILLED"'.
	self value: 'substream2.body' is: '[0x61, 0x20, 0x63, 0x61, 0x74]'.
	self value: 'substream2.number' is: '103'
]

{ #category : 'tests' }
KSOfficialTest >> testExprIoPosBits [

	self read: 'expr_io_pos_bits' from: 'process_xor_4.bin'.
	self value: 'foo' is: '7'.
	self value: 'bar' is: '12'.
	self value: 'baz' is: 'true'.
	self value: 'qux' is: '59'
]

{ #category : 'tests' }
KSOfficialTest >> testExprIoTernary [

	self read: 'expr_io_ternary' from: 'if_struct.bin'.
	self value: 'one_or_two_io_size1' is: '8'.
	self value: 'one_or_two_io_size2' is: '8'.
	self value: 'one_or_two_io_size_add_3' is: '11'
]

{ #category : 'tests' }
KSOfficialTest >> testExprMod [

	self read: 'expr_mod' from: 'fixed_struct.bin'.
	self value: 'int_u' is: '1262698832'.
	self value: 'int_s' is: '-52947'.
	self value: 'mod_pos_const' is: '9'.
	self value: 'mod_neg_const' is: '4'.
	self value: 'mod_pos_seq' is: '5'.
	self value: 'mod_neg_seq' is: '2'
]

{ #category : 'tests' }
KSOfficialTest >> testExprOpsParens [

	self read: 'expr_ops_parens' from: 'enum_negative.bin'.
	self value: 'i_sum_to_str' is: '"29"'.
	self value: 'f_sum_to_int' is: '9'.
	self value: 'str_concat_len' is: '10'.
	self value: 'str_concat_rev' is: '"9876543210"'.
	self value: 'str_concat_substr_2_to_7' is: '"23456"'.
	self value: 'str_concat_to_i' is: '123456789'.
	self value: 'bool_eq' is: '0'.
	self value: 'bool_and' is: '0'.
	self value: 'bool_or' is: '1'
]

{ #category : 'tests' }
KSOfficialTest >> testExprSizeofType0 [

	self read: 'expr_sizeof_type_0' from: 'fixed_struct.bin'.
	self value: 'sizeof_block' is: '1 + 4 + 2'
]

{ #category : 'tests' }
KSOfficialTest >> testExprSizeofType1 [

	self read: 'expr_sizeof_type_1' from: 'fixed_struct.bin'.
	self value: 'sizeof_block' is: '1 + 4 + 2 + 4'.
	self value: 'sizeof_subblock' is: '4'
]

{ #category : 'tests' }
KSOfficialTest >> testExprSizeofValue0 [

	self read: 'expr_sizeof_value_0' from: 'fixed_struct.bin'.
	self value: 'self_sizeof' is: '1 + 4 + 2 + 2'.
	self value: 'sizeof_block' is: '1 + 4 + 2'.
	self value: 'sizeof_block_a' is: '1'.
	self value: 'sizeof_block_b' is: '4'.
	self value: 'sizeof_block_c' is: '2'
]

{ #category : 'tests' }
KSOfficialTest >> testExprSizeofValueSized [

	self read: 'expr_sizeof_value_sized' from: 'fixed_struct.bin'.
	self value: 'self_sizeof' is: '12 + 2'.
	self value: 'sizeof_block' is: '12'.
	self value: 'sizeof_block_a' is: '1'.
	self value: 'sizeof_block_b' is: '4'.
	self value: 'sizeof_block_c' is: '2'
]

{ #category : 'tests' }
KSOfficialTest >> testExprStrEncodings [

	self read: 'expr_str_encodings' from: 'str_encodings.bin'.
	self value: 'str1_eq' is: 'true'.
	self value: 'str2_eq' is: 'true'.
	self value: 'str3_eq' is: 'true'.
	self value: 'str3_eq_str2' is: 'true'.
	self value: 'str4_eq' is: 'true'.
	self value: 'str4_gt_str_calc' is: 'true'.
	self value: 'str4_gt_str_from_bytes' is: 'true'
]

{ #category : 'tests' }
KSOfficialTest >> testExprStrOps [

	self read: 'expr_str_ops' from: 'term_strz.bin'.
	self value: 'one' is: '"foo|b"'.
	self value: 'one_len' is: '5'.
	self value: 'one_rev' is: '"b|oof"'.
	self value: 'one_substr_0_to_3' is: '"foo"'.
	self value: 'one_substr_2_to_5' is: '"o|b"'.
	self value: 'one_substr_3_to_3' is: '""'.
	self value: 'one_substr_0_to_0' is: '""'.
	self value: 'two' is: '"0123456789"'.
	self value: 'two_len' is: '10'.
	self value: 'two_rev' is: '"9876543210"'.
	self value: 'two_substr_0_to_7' is: '"0123456"'.
	self value: 'two_substr_4_to_10' is: '"456789"'.
	self value: 'two_substr_0_to_10' is: '"0123456789"'.
	self value: 'to_i_attr' is: '9173'.
	self value: 'to_i_r10' is: '-72'.
	self value: 'to_i_r2' is: '86'.
	self value: 'to_i_r8' is: '0o721'.
	self value: 'to_i_r16' is: '18383'
]

{ #category : 'tests' }
KSOfficialTest >> testExprToITrailing [

	self read: 'expr_to_i_trailing' from: 'term_strz.bin'.
	self value: 'to_i_r10' failsWith: KSConversionError.
	self value: 'to_i_r16' is: '152517308'.
	self value: 'to_i_garbage' failsWith: KSConversionError
]

{ #category : 'tests' }
KSOfficialTest >> testFixedContents [

	self read: 'fixed_contents' from: 'fixed_struct.bin'
]

{ #category : 'tests' }
KSOfficialTest >> testFixedStruct [

	self read: 'fixed_struct' from: 'fixed_struct.bin'.
	self value: 'hdr.uint8' is: '255'.
	self value: 'hdr.uint16' is: '65535'.
	self value: 'hdr.uint32' is: '4294967295'.
	self value: 'hdr.uint64' is: '18446744073709551615'.
	self value: 'hdr.sint8' is: '-1'.
	self value: 'hdr.sint16' is: '-1'.
	self value: 'hdr.sint32' is: '-1'.
	self value: 'hdr.sint64' is: '-1'.
	self value: 'hdr.uint16le' is: '66'.
	self value: 'hdr.uint32le' is: '66'.
	self value: 'hdr.uint64le' is: '66'.
	self value: 'hdr.sint16le' is: '-66'.
	self value: 'hdr.sint32le' is: '-66'.
	self value: 'hdr.sint64le' is: '-66'.
	self value: 'hdr.uint16be' is: '66'.
	self value: 'hdr.uint32be' is: '66'.
	self value: 'hdr.uint64be' is: '66'.
	self value: 'hdr.sint16be' is: '-66'.
	self value: 'hdr.sint32be' is: '-66'.
	self value: 'hdr.sint64be' is: '-66'
]

{ #category : 'tests' }
KSOfficialTest >> testFloatToI [

	self read: 'float_to_i' from: 'floating_points.bin'.
	self value: 'single_value' is: '0.5'.
	self value: 'double_value' is: '0.25'.
	self value: 'single_value_if' is: '0.5'.
	self value: 'double_value_if' is: '0.25'.
	self value: 'single_i' is: '0'.
	self value: 'double_i' is: '0'.
	self value: 'single_if_i' is: '0'.
	self value: 'double_if_i' is: '0'.
	self value: 'float1_i' is: '1'.
	self value: 'float2_i' is: '1'.
	self value: 'float3_i' is: '1'.
	self value: 'float4_i' is: '-2'.
	self value: 'calc_if_i' is: '13'
]

{ #category : 'tests' }
KSOfficialTest >> testFloatingPoints [

	self read: 'floating_points' from: 'floating_points.bin'.
	self value: 'single_value' is: '0.5.as<f4>'.
	self value: 'single_value_be' is: '0.5.as<f4>'.
	self value: 'double_value' is: '0.25'.
	self value: 'double_value_be' is: '0.25'.
	self value: 'approximate_value' is: '1.2345'.
	self value: 'single_value_plus_int' is: '1.5'.
	self value: 'single_value_plus_float' is: '1.0'.
	self value: 'double_value_plus_float' is: '0.3'
]

{ #category : 'tests' }
KSOfficialTest >> testHelloWorld [

	self read: 'hello_world' from: 'fixed_struct.bin'.
	self value: 'one' is: '80'
]

{ #category : 'tests' }
KSOfficialTest >> testIfInstances [

	self read: 'if_instances' from: 'fixed_struct.bin'.
	self value: 'never_happens' is: 'null'
]

{ #category : 'tests' }
KSOfficialTest >> testIfStruct [

	self read: 'if_struct' from: 'if_struct.bin'.
	self value: 'op1.opcode' is: '83'.
	self value: 'op1.arg_tuple' is: 'null'.
	self value: 'op1.arg_str.str' is: '"foo"'.
	self value: 'op2.opcode' is: '84'.
	self value: 'op2.arg_tuple.num1' is: '66'.
	self value: 'op2.arg_tuple.num2' is: '67'.
	self value: 'op2.arg_str' is: 'null'.
	self value: 'op3.opcode' is: '83'.
	self value: 'op3.arg_tuple' is: 'null'.
	self value: 'op3.arg_str.str' is: '"bar"'
]

{ #category : 'tests' }
KSOfficialTest >> testIfValues [

	self read: 'if_values' from: 'fixed_struct.bin'.
	self value: 'codes[0].opcode' is: '80'.
	self value: 'codes[0].half_opcode' is: '40'.
	self value: 'codes[1].opcode' is: '65'.
	self value: 'codes[1].half_opcode' is: 'null'.
	self value: 'codes[2].opcode' is: '67'.
	self value: 'codes[2].half_opcode' is: 'null'
]

{ #category : 'tests' }
KSOfficialTest >> testImports0 [

	self read: 'imports0' from: 'fixed_struct.bin'.
	self value: 'two' is: '80'.
	self value: 'hw.one' is: '65'.
	self value: 'hw_one' is: '65'
]

{ #category : 'tests' }
KSOfficialTest >> testImportsAbs [

	self read: 'imports_abs' from: 'fixed_struct.bin'.
	self value: 'len.value' is: '80'.
	self value: 'body.length' is: '80'
]

{ #category : 'tests' }
KSOfficialTest >> testImportsAbsAbs [

	self read: 'imports_abs_abs' from: 'fixed_struct.bin'.
	self value: 'one' is: '80'.
	self value: 'two.one' is: '65'.
	self value: 'two.two.one' is: '67'
]

{ #category : 'tests' }
KSOfficialTest >> testImportsAbsRel [

	self read: 'imports_abs_rel' from: 'fixed_struct.bin'.
	self value: 'one' is: '80'.
	self value: 'two.one' is: '65'.
	self value: 'two.two.one' is: '67'
]

{ #category : 'tests' }
KSOfficialTest >> testImportsCastToImported [

	self read: 'imports_cast_to_imported' from: 'process_xor_4.bin'.
	self value: 'hw.one' is: '236'.
	self value: 'two.hw_one' is: '236'
]

{ #category : 'tests' }
KSOfficialTest >> testImportsCastToImported2 [

	self read: 'imports_cast_to_imported2' from: 'process_xor_4.bin'.
	self value: 'hw.one' is: '236'.
	self value: 'two.hw.one' is: '236'
]

{ #category : 'tests' }
KSOfficialTest >> testImportsCircularA [

	self read: 'imports_circular_a' from: 'fixed_struct.bin'.
	self value: 'code' is: '80'.
	self value: 'two.initial' is: '65'.
	self value: 'two.back_ref.code' is: '67'.
	self value: 'two.back_ref.two.initial' is: '75'.
	self value: 'two.back_ref.two.back_ref' is: 'null'
]

{ #category : 'tests' }
KSOfficialTest >> testImportsCircularB [

	self load: 'imports_circular_b'
]

{ #category : 'tests' }
KSOfficialTest >> testImportsParamsDefArrayUsertypeImported [

	self read: 'imports_params_def_array_usertype_imported' from: 'process_xor_4.bin'.
	self value: 'hws.size' is: '2'.
	self value: 'hws[0].one' is: '236'.
	self value: 'hws[1].one' is: '187'.
	self value: 'two.hw0_one' is: '236'.
	self value: 'two.hw1_one' is: '187'
]

{ #category : 'tests' }
KSOfficialTest >> testImportsParamsDefEnumImported [

	self read: 'imports_params_def_enum_imported' from: 'enum_0.bin'.
	self value: 'one.pet_1' is: 'enum_0::animal::cat'.
	self value: 'one.pet_2' is: 'enum_deep::container1::container2::animal::hare'.
	self value: 'two.pet_1_param' is: 'enum_0::animal::cat'.
	self value: 'two.pet_2_param' is: 'enum_deep::container1::container2::animal::hare'
]

{ #category : 'tests' }
KSOfficialTest >> testImportsParamsDefUsertypeImported [

	self read: 'imports_params_def_usertype_imported' from: 'process_xor_4.bin'.
	self value: 'hw.one' is: '236'.
	self value: 'two.hw_one' is: '236'
]

{ #category : 'tests' }
KSOfficialTest >> testImportsRel1 [

	self read: 'imports_rel_1' from: 'fixed_struct.bin'.
	self value: 'one' is: '80'.
	self value: 'two.one' is: '65'.
	self value: 'two.two.one' is: '67'
]

{ #category : 'tests' }
KSOfficialTest >> testIndexSizes [

	self read: 'index_sizes' from: 'index_sizes.bin'.
	self value: 'qty' is: '3'.
	self value: 'sizes[0]' is: '1'.
	self value: 'sizes[1]' is: '8'.
	self value: 'sizes[2]' is: '4'.
	self value: 'bufs[0]' is: '"A"'.
	self value: 'bufs[1]' is: '"BBBBBBBB"'.
	self value: 'bufs[2]' is: '"CCCC"'
]

{ #category : 'tests' }
KSOfficialTest >> testIndexToParamEos [

	self read: 'index_to_param_eos' from: 'index_sizes.bin'.
	self value: 'qty' is: '3'.
	self value: 'sizes[0]' is: '1'.
	self value: 'sizes[1]' is: '8'.
	self value: 'sizes[2]' is: '4'.
	self value: 'blocks[0].buf' is: '"A"'.
	self value: 'blocks[1].buf' is: '"BBBBBBBB"'.
	self value: 'blocks[2].buf' is: '"CCCC"'
]

{ #category : 'tests' }
KSOfficialTest >> testIndexToParamExpr [

	self read: 'index_to_param_expr' from: 'index_sizes.bin'.
	self value: 'qty' is: '3'.
	self value: 'sizes[0]' is: '1'.
	self value: 'sizes[1]' is: '8'.
	self value: 'sizes[2]' is: '4'.
	self value: 'blocks[0].buf' is: '"A"'.
	self value: 'blocks[1].buf' is: '"BBBBBBBB"'.
	self value: 'blocks[2].buf' is: '"CCCC"'
]

{ #category : 'tests' }
KSOfficialTest >> testIndexToParamUntil [

	self read: 'index_to_param_until' from: 'index_sizes.bin'.
	self value: 'qty' is: '3'.
	self value: 'sizes[0]' is: '1'.
	self value: 'sizes[1]' is: '8'.
	self value: 'sizes[2]' is: '4'.
	self value: 'blocks[0].buf' is: '"A"'.
	self value: 'blocks[1].buf' is: '"BBBBBBBB"'.
	self value: 'blocks[2].buf' is: '"CCCC"'
]

{ #category : 'tests' }
KSOfficialTest >> testInstanceInRepeatExpr [

	self read: 'instance_in_repeat_expr' from: 'instance_in_repeat_expr.bin'.
	self value: 'chunks.size' is: '2'.
	self value: 'chunks[0].offset' is: '16'.
	self value: 'chunks[0].len' is: '8312'.
	self value: 'chunks[1].offset' is: '8328'.
	self value: 'chunks[1].len' is: '15'
]

{ #category : 'tests' }
KSOfficialTest >> testInstanceInRepeatUntil [

	self read: 'instance_in_repeat_until' from: 'repeat_until_s4.bin'.
	self value: 'entries.size' is: '5'.
	self value: 'entries[0]' is: '66'.
	self value: 'entries[1]' is: '0'.
	self value: 'entries[2]' is: '4919'.
	self value: 'entries[3]' is: '0'.
	self value: 'entries[4]' is: '-1'
]

{ #category : 'tests' }
KSOfficialTest >> testInstanceInSized [

	self read: 'instance_in_sized' from: 'process_rotate.bin'.
	self value: 'cont.seq_sized.seq_f' is: '9'.
	self value: 'cont.seq_sized.inst_invoked' is: '172'.
	self value: 'cont.seq_sized.inst_unused_by_seq' is: '[0x8d, 0x8d]'.
	self value: 'cont.seq_in_stream.seq_f' is: '237'.
	self value: 'cont.seq_in_stream.inst' is: '[0xba, 0x7b, 0x93]'.
	self value: 'cont.inst_in_stream.seq_f' is: '99'.
	self value: 'cont.inst_in_stream.inst' is: '[0x23, 0x01, 0x2a]'.
	self value: 'cont.inst_sized.seq_f' is: '52'.
	self value: 'cont.inst_sized.inst_invoked' is: '178'.
	self value: 'cont.inst_sized.inst_unused_by_seq' is: '[0x39, 0xb2]'
]

{ #category : 'tests' }
KSOfficialTest >> testInstanceIoUser [

	self read: 'instance_io_user' from: 'instance_io.bin'.
	self value: 'qty_entries' is: '3'.
	self value: 'entries[0].name' is: '"the"'.
	self value: 'entries[1].name' is: '"rainy"'.
	self value: 'entries[2].name' is: '"day it is"'
]

{ #category : 'tests' }
KSOfficialTest >> testInstanceIoUserEarlier [

	self read: 'instance_io_user_earlier' from: 'switch_opcodes2.bin'.
	self value: 'sized_a.content' is: '83'.
	self value: 'into_a.inst.content' is: '102'.
	self value: 'a_mid' is: '28527'.
	self value: 'into_a.inst.last' is: '0'.
	self value: 'sized_a.last' is: '88'.
	self value: 'sized_b.content' is: '66'.
	self value: 'into_b.inst.content' is: '0'.
	self value: 'b_mid' is: '0'.
	self value: 'into_b.inst.last' is: '89'.
	self value: 'sized_b.last' is: '254'.
	self value: 'into_b.indicator' is: '202'.
	self value: 'into_a_skipped.indicator' is: '0'.
	self value: 'into_a_skipped.inst._io.size' is: '0'.
	self value: 'into_a.indicator' is: '0'.
	self value: 'into_a.bar' is: '73'.
	self value: 'last_accessor.v' is: '7'
]

{ #category : 'tests' }
KSOfficialTest >> testInstanceStd [

	self read: 'instance_std' from: 'str_encodings.bin'.
	self value: 'header' is: '"Some "'
]

{ #category : 'tests' }
KSOfficialTest >> testInstanceStdArray [

	self read: 'instance_std_array' from: 'instance_std_array.bin'.
	self value: 'ofs' is: '16'.
	self value: 'qty_entries' is: '3'.
	self value: 'entry_size' is: '4'.
	self value: 'entries.size' is: '3'.
	self value: 'entries[0]' is: '[0x11, 0x11, 0x11, 0x11]'.
	self value: 'entries[1]' is: '[0x22, 0x22, 0x22, 0x22]'.
	self value: 'entries[2]' is: '[0x33, 0x33, 0x33, 0x33]'
]

{ #category : 'tests' }
KSOfficialTest >> testInstanceUserArray [

	self read: 'instance_user_array' from: 'instance_std_array.bin'.
	self value: 'ofs' is: '16'.
	self value: 'qty_entries' is: '3'.
	self value: 'entry_size' is: '4'.
	self value: 'user_entries.size' is: '3'.
	self value: 'user_entries[0].word1' is: '4369'.
	self value: 'user_entries[0].word2' is: '4369'.
	self value: 'user_entries[1].word1' is: '8738'.
	self value: 'user_entries[1].word2' is: '8738'.
	self value: 'user_entries[2].word1' is: '13107'.
	self value: 'user_entries[2].word2' is: '13107'
]

{ #category : 'tests' }
KSOfficialTest >> testIntegers [

	self read: 'integers' from: 'fixed_struct.bin'.
	self value: 'uint8' is: '255'.
	self value: 'uint16' is: '65535'.
	self value: 'uint32' is: '4294967295'.
	self value: 'uint64' is: '18446744073709551615'.
	self value: 'sint8' is: '-1'.
	self value: 'sint16' is: '-1'.
	self value: 'sint32' is: '-1'.
	self value: 'sint64' is: '-1'.
	self value: 'uint16le' is: '66'.
	self value: 'uint32le' is: '66'.
	self value: 'uint64le' is: '66'.
	self value: 'sint16le' is: '-66'.
	self value: 'sint32le' is: '-66'.
	self value: 'sint64le' is: '-66'.
	self value: 'uint16be' is: '66'.
	self value: 'uint32be' is: '66'.
	self value: 'uint64be' is: '66'.
	self value: 'sint16be' is: '-66'.
	self value: 'sint32be' is: '-66'.
	self value: 'sint64be' is: '-66'
]

{ #category : 'tests' }
KSOfficialTest >> testIntegersDoubleOverflow [

	self read: 'integers_double_overflow' from: 'integers_double_overflow.bin'.
	self value: 'signed_safe_min_be' is: '-9007199254740991'.
	self value: 'signed_safe_min_le' is: '-9007199254740991'.
	self value: 'signed_safe_max_be' is: '9007199254740991'.
	self value: 'signed_safe_max_le' is: '9007199254740991'.
	self value: 'signed_unsafe_neg_be.to_s' is: '"-9007199254740993"'.
	self value: 'signed_unsafe_neg_le.to_s' is: '"-9007199254740993"'.
	self value: 'signed_unsafe_pos_be.to_s' is: '"9007199254740993"'.
	self value: 'signed_unsafe_pos_be.to_s' is: '"9007199254740993"'
]

{ #category : 'tests' }
KSOfficialTest >> testIntegersMinMax [

	self read: 'integers_min_max' from: 'integers_min_max.bin'.
	self value: 'unsigned_min.u1' is: '0'.
	self value: 'unsigned_min.u2le' is: '0'.
	self value: 'unsigned_min.u4le' is: '0'.
	self value: 'unsigned_min.u8le' is: '0'.
	self value: 'unsigned_min.u2be' is: '0'.
	self value: 'unsigned_min.u4be' is: '0'.
	self value: 'unsigned_min.u8be' is: '0'.
	self value: 'unsigned_max.u1' is: '255'.
	self value: 'unsigned_max.u2le' is: '65535'.
	self value: 'unsigned_max.u4le' is: '4294967295'.
	self value: 'unsigned_max.u8le' is: '18446744073709551615'.
	self value: 'unsigned_max.u2be' is: '65535'.
	self value: 'unsigned_max.u4be' is: '4294967295'.
	self value: 'unsigned_max.u8be' is: '18446744073709551615'.
	self value: 'signed_min.s1' is: '-128'.
	self value: 'signed_min.s2le' is: '-32768'.
	self value: 'signed_min.s4le' is: '-2147483648'.
	self value: 'signed_min.s8le' is: '-9223372036854775808'.
	self value: 'signed_min.s2be' is: '-32768'.
	self value: 'signed_min.s4be' is: '-2147483648'.
	self value: 'signed_min.s8be' is: '-9223372036854775808'.
	self value: 'signed_max.s1' is: '127'.
	self value: 'signed_max.s2le' is: '32767'.
	self value: 'signed_max.s4le' is: '2147483647'.
	self value: 'signed_max.s8le' is: '9223372036854775807'.
	self value: 'signed_max.s2be' is: '32767'.
	self value: 'signed_max.s4be' is: '2147483647'.
	self value: 'signed_max.s8be' is: '9223372036854775807'
]

{ #category : 'tests' }
KSOfficialTest >> testIoLocalVar [

	self read: 'io_local_var' from: 'full256.bin'.
	self value: 'skip' is: '[0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19]'.
	self value: 'followup' is: '20'
]

{ #category : 'tests' }
KSOfficialTest >> testJsSignedRightShift [

	self read: 'js_signed_right_shift' from: 'fixed_struct.bin'.
	self value: 'should_be_40000000' is: '1073741824'.
	self value: 'should_be_a00000' is: '10485760'
]

{ #category : 'tests' }
KSOfficialTest >> testMetaTags [

	self read: 'meta_tags' from: 'fixed_struct.bin'
]

{ #category : 'tests' }
KSOfficialTest >> testMetaXref [

	self read: 'meta_xref' from: 'fixed_struct.bin'
]

{ #category : 'tests' }
KSOfficialTest >> testMultipleUse [

	self read: 'multiple_use' from: 'position_abs.bin'.
	self value: 't1.first_use.value' is: '32'.
	self value: 't2.second_use.value' is: '32'
]

{ #category : 'tests' }
KSOfficialTest >> testNameClashImportVsInst [

	self read: 'name_clash_import_vs_inst' from: 'fixed_struct.bin'.
	self value: 'integers.uint8' is: '255'.
	self value: 'std' is: '3'
]

{ #category : 'tests' }
KSOfficialTest >> testNavParent [

	self read: 'nav_parent' from: 'nav.bin'.
	self value: 'header.qty_entries' is: '2'.
	self value: 'header.filename_len' is: '8'.
	self value: 'index.entries.size' is: '2'.
	self value: 'index.entries[0].filename' is: '"FIRST___"'.
	self value: 'index.entries[1].filename' is: '"SECOND__"'
]

{ #category : 'tests' }
KSOfficialTest >> testNavParent2 [

	self read: 'nav_parent2' from: 'nav_parent2.bin'.
	self value: 'ofs_tags' is: '8'.
	self value: 'num_tags' is: '2'.
	self value: 'tags[0].name' is: '"RAHC"'.
	self value: 'tags[0].ofs' is: '32'.
	self value: 'tags[0].num_items' is: '3'.
	self value: 'tags[0].tag_content.content' is: '"foo"'.
	self value: 'tags[1].name' is: '"RAHC"'.
	self value: 'tags[1].ofs' is: '35'.
	self value: 'tags[1].num_items' is: '6'.
	self value: 'tags[1].tag_content.content' is: '"barbaz"'
]

{ #category : 'tests' }
KSOfficialTest >> testNavParent3 [

	self read: 'nav_parent3' from: 'nav_parent2.bin'.
	self value: 'ofs_tags' is: '8'.
	self value: 'num_tags' is: '2'.
	self value: 'tags[0].name' is: '"RAHC"'.
	self value: 'tags[0].ofs' is: '32'.
	self value: 'tags[0].num_items' is: '3'.
	self value: 'tags[0].tag_content.content' is: '"foo"'.
	self value: 'tags[1].name' is: '"RAHC"'.
	self value: 'tags[1].ofs' is: '35'.
	self value: 'tags[1].num_items' is: '6'.
	self value: 'tags[1].tag_content.content' is: '"barbaz"'
]

{ #category : 'tests' }
KSOfficialTest >> testNavParentFalse [

	self read: 'nav_parent_false' from: 'nav_parent_codes.bin'.
	self value: 'child_size' is: '3'.
	self value: 'element_a.foo.code' is: '73'.
	self value: 'element_a.foo.more' is: '[0x31, 0x32, 0x33]'.
	self value: 'element_a.bar.foo.code' is: '66'.
	self value: 'element_b.foo.code' is: '98'
]

{ #category : 'tests' }
KSOfficialTest >> testNavParentFalse2 [

	self read: 'nav_parent_false2' from: 'fixed_struct.bin'.
	self value: 'parentless.foo' is: '80'
]

{ #category : 'tests' }
KSOfficialTest >> testNavParentOverride [

	self read: 'nav_parent_override' from: 'nav_parent_codes.bin'.
	self value: 'child_size' is: '3'.
	self value: 'child_1.data' is: '[0x49, 0x31, 0x32]'.
	self value: 'mediator_2.child_2.data' is: '[0x33, 0x42, 0x62]'
]

{ #category : 'tests' }
KSOfficialTest >> testNavParentRecursive [

	self read: 'nav_parent_recursive' from: 'enum_negative.bin'.
	self value: 'value' is: '255'.
	self value: 'next.value' is: '1'.
	self value: 'next.parent_value' is: '255'.
	self value: 'next.next' is: 'null'
]

{ #category : 'tests' }
KSOfficialTest >> testNavParentSwitch [

	self read: 'nav_parent_switch' from: 'nav_parent_switch.bin'.
	self value: 'category' is: '1'.
	self value: 'content.as<nav_parent_switch::element_1>.foo' is: '66'.
	self value: 'content.as<nav_parent_switch::element_1>.subelement.bar' is: '255'
]

{ #category : 'tests' }
KSOfficialTest >> testNavParentSwitchCast [

	self read: 'nav_parent_switch_cast' from: 'switch_integers.bin'.
	self value: 'main.buf_type' is: '1'.
	self value: 'main.flag' is: '7'.
	self value: 'main.buf.as<nav_parent_switch_cast::foo::one>.branch.flag' is: '7'
]

{ #category : 'tests' }
KSOfficialTest >> testNavParentVsValueInst [

	self read: 'nav_parent_vs_value_inst' from: 'term_strz.bin'.
	self value: 's1' is: '"foo"'
]

{ #category : 'tests' }
KSOfficialTest >> testNavRoot [

	self read: 'nav_root' from: 'nav.bin'.
	self value: 'header.qty_entries' is: '2'.
	self value: 'header.filename_len' is: '8'.
	self value: 'index.entries.size' is: '2'.
	self value: 'index.entries[0].filename' is: '"FIRST___"'.
	self value: 'index.entries[1].filename' is: '"SECOND__"'
]

{ #category : 'tests' }
KSOfficialTest >> testNavRootRecursive [

	self read: 'nav_root_recursive' from: 'enum_negative.bin'.
	self value: 'value' is: '255'.
	self value: 'next.value' is: '1'.
	self value: 'next.root_value' is: '255'.
	self value: 'next.next' is: 'null'
]

{ #category : 'tests' }
KSOfficialTest >> testNestedSameName [

	self read: 'nested_same_name' from: 'repeat_n_struct.bin'.
	self value: 'main_data.main_size' is: '2'.
	self value: 'main_data.foo.data' is: '[0x10, 0x00, 0x00, 0x00]'
]

{ #category : 'tests' }
KSOfficialTest >> testNestedSameName2 [

	self read: 'nested_same_name2' from: 'nested_same_name2.bin'.
	self value: 'version' is: '66'.
	self value: 'main_data.main_size' is: '2'.
	self value: 'main_data.foo.data1' is: '[0x11, 0x11, 0x11, 0x11]'.
	self value: 'dummy.dummy_size' is: '3'.
	self value: 'dummy.foo.data2' is: '[0x22, 0x22, 0x22, 0x22, 0x22, 0x22]'
]

{ #category : 'tests' }
KSOfficialTest >> testNestedTypeParam [

	self read: 'nested_type_param' from: 'term_strz.bin'.
	self value: 'main_seq.my_len' is: '5'.
	self value: 'main_seq.body' is: '"foo|b"'
]

{ #category : 'tests' }
KSOfficialTest >> testNestedTypes [

	self read: 'nested_types' from: 'fixed_struct.bin'.
	self value: 'one.typed_at_root.value_b' is: '80'.
	self value: 'one.typed_here.value_c' is: '65'.
	self value: 'two.value_b' is: '67'
]

{ #category : 'tests' }
KSOfficialTest >> testNestedTypes2 [

	self read: 'nested_types2' from: 'fixed_struct.bin'.
	self value: 'one.typed_at_root.value_b' is: '80'.
	self value: 'one.typed_here1.value_c' is: '65'.
	self value: 'one.typed_here1.typed_here.value_d' is: '67'.
	self value: 'one.typed_here1.typed_parent.value_cc' is: '75'.
	self value: 'one.typed_here1.typed_root.value_b' is: '45'.
	self value: 'one.typed_here2.value_cc' is: '49'.
	self value: 'two.value_b' is: '-1'
]

{ #category : 'tests' }
KSOfficialTest >> testNestedTypes3 [

	self read: 'nested_types3' from: 'fixed_struct.bin'.
	self value: 'a_cc.value_cc' is: '80'.
	self value: 'a_c_d.value_d' is: '65'.
	self value: 'b.value_b' is: '67'.
	self value: 'b.a_cc.value_cc' is: '75'.
	self value: 'b.a_c_d.value_d' is: '45'
]

{ #category : 'tests' }
KSOfficialTest >> testNestedTypesImport [

	self read: 'nested_types_import' from: 'fixed_struct.bin'.
	self value: 'a_cc.value_cc' is: '80'.
	self value: 'a_c_d.value_d' is: '65'.
	self value: 'b.value_b' is: '67'.
	self value: 'b.a_cc.value_cc' is: '75'.
	self value: 'b.a_c_d.value_d' is: '45'.
	self value: 'a_cc._parent' is: 'null'.
	self value: 'a_cc._root' is: 'null'.
	self value: 'a_c_d._parent' is: 'null'.
	self value: 'a_c_d._root' is: 'null'.
	self value: 'b._parent' is: 'null'.
	self value: 'b._root' is: 'null'
]

{ #category : 'tests' }
KSOfficialTest >> testNonStandard [

	self read: 'non_standard' from: 'fixed_struct.bin'.
	self value: 'foo' is: '80'
]

{ #category : 'tests' }
KSOfficialTest >> testOpaqueExternalType [

	self read: 'opaque_external_type' from: 'term_strz.bin'.
	self value: 'hw.one.as<u1>' is: '102'
]

{ #category : 'tests' }
KSOfficialTest >> testOpaqueExternalType02Child [

	self load: 'opaque_external_type_02_child'
]

{ #category : 'tests' }
KSOfficialTest >> testOpaqueExternalType02Parent [

	self load: 'opaque_external_type_02_parent'
]

{ #category : 'tests' }
KSOfficialTest >> testOpaqueWithParam [

	self load: 'opaque_with_param'
]

{ #category : 'tests' }
KSOfficialTest >> testOptionalId [

	self read: 'optional_id' from: 'fixed_struct.bin'
]

{ #category : 'tests' }
KSOfficialTest >> testParamsCall [

	self read: 'params_call' from: 'term_strz.bin'.
	self value: 'buf1.body' is: '"foo|b"'.
	self value: 'buf2.body' is: '"ar|ba"'.
	self value: 'buf2.trailer' is: '122'
]

{ #category : 'tests' }
KSOfficialTest >> testParamsCallExtraParens [

	self read: 'params_call_extra_parens' from: 'term_strz.bin'.
	self value: 'buf1.body' is: '"foo|b"'
]

{ #category : 'tests' }
KSOfficialTest >> testParamsDef [

	self load: 'params_def'
]

{ #category : 'tests' }
KSOfficialTest >> testParamsDefArrayUsertypeImported [

	self load: 'params_def_array_usertype_imported'
]

{ #category : 'tests' }
KSOfficialTest >> testParamsDefEnumImported [

	self load: 'params_def_enum_imported'
]

{ #category : 'tests' }
KSOfficialTest >> testParamsDefUsertypeImported [

	self load: 'params_def_usertype_imported'
]

{ #category : 'tests' }
KSOfficialTest >> testParamsEnum [

	self read: 'params_enum' from: 'enum_0.bin'.
	self value: 'one' is: 'params_enum::animal::cat'.
	self value: 'invoke_with_param.is_cat' is: 'true'
]

{ #category : 'tests' }
KSOfficialTest >> testParamsPassArrayInt [

	self read: 'params_pass_array_int' from: 'position_to_end.bin'.
	self value: 'pass_ints.nums.size' is: '3'.
	self value: 'pass_ints.nums[0]' is: '513'.
	self value: 'pass_ints.nums[1]' is: '1027'.
	self value: 'pass_ints.nums[2]' is: '1541'.
	self value: 'pass_ints_calc.nums.size' is: '2'.
	self value: 'pass_ints_calc.nums[0]' is: '27643'.
	self value: 'pass_ints_calc.nums[1]' is: '7'
]

{ #category : 'tests' }
KSOfficialTest >> testParamsPassArrayIo [

	self read: 'params_pass_array_io' from: 'enum_negative.bin'.
	self value: 'first.foo' is: '255'.
	self value: 'one.buf' is: '[1]'
]

{ #category : 'tests' }
KSOfficialTest >> testParamsPassArrayStr [

	self read: 'params_pass_array_str' from: 'term_strz.bin'.
	self value: 'pass_str_array.strs.size' is: '3'.
	self value: 'pass_str_array.strs[0]' is: '"fo"'.
	self value: 'pass_str_array.strs[1]' is: '"o|"'.
	self value: 'pass_str_array.strs[2]' is: '"ba"'.
	self value: 'pass_str_array_calc.strs.size' is: '2'.
	self value: 'pass_str_array_calc.strs[0]' is: '"aB"'.
	self value: 'pass_str_array_calc.strs[1]' is: '"Cd"'
]

{ #category : 'tests' }
KSOfficialTest >> testParamsPassArrayStruct [

	self read: 'params_pass_array_struct' from: 'position_to_end.bin'.
	self value: 'pass_structs.structs.size' is: '2'.
	self value: 'pass_structs.structs[0].as<params_pass_array_struct::foo>.f' is: '1'.
	self value: 'pass_structs.structs[1].as<params_pass_array_struct::bar>.b' is: '2'
]

{ #category : 'tests' }
KSOfficialTest >> testParamsPassArrayUsertype [

	self read: 'params_pass_array_usertype' from: 'position_to_end.bin'.
	self value: 'pass_blocks.bar.size' is: '2'.
	self value: 'pass_blocks.bar[0].foo' is: '1'.
	self value: 'pass_blocks.bar[1].foo' is: '2'.
	self value: 'pass_blocks.one' is: '[3]'.
	self value: 'pass_blocks.two' is: '[4, 5]'
]

{ #category : 'tests' }
KSOfficialTest >> testParamsPassBool [

	self read: 'params_pass_bool' from: 'term_strz.bin'.
	self value: 's_false' is: 'false'.
	self value: 's_true' is: 'true'.
	self value: 'seq_b1.arg' is: 'true'.
	self value: 'seq_b1.foo.size' is: '1'.
	self value: 'seq_bool.arg' is: 'false'.
	self value: 'seq_bool.foo.size' is: '2'.
	self value: 'literal_b1.arg' is: 'false'.
	self value: 'literal_b1.foo.size' is: '2'.
	self value: 'literal_bool.arg' is: 'true'.
	self value: 'literal_bool.foo.size' is: '1'.
	self value: 'inst_b1.arg' is: 'true'.
	self value: 'inst_b1.foo.size' is: '1'.
	self value: 'inst_bool.arg' is: 'false'.
	self value: 'inst_bool.foo.size' is: '2'
]

{ #category : 'tests' }
KSOfficialTest >> testParamsPassIo [

	self read: 'params_pass_io' from: 'enum_negative.bin'.
	self value: 'first.foo' is: '255'.
	self value: 'one.buf' is: '[1]'
]

{ #category : 'tests' }
KSOfficialTest >> testParamsPassStruct [

	self read: 'params_pass_struct' from: 'enum_negative.bin'.
	self value: 'first.foo' is: '255'.
	self value: 'one.bar.qux' is: '1'.
	self value: 'one.foo.as<params_pass_struct::block>.foo' is: '255'.
	self value: 'one.bar.foo.as<params_pass_struct::block>.foo' is: '255'
]

{ #category : 'tests' }
KSOfficialTest >> testParamsPassUsertype [

	self read: 'params_pass_usertype' from: 'position_in_seq.bin'.
	self value: 'first.foo' is: '1'.
	self value: 'one.buf' is: '[2]'
]

{ #category : 'tests' }
KSOfficialTest >> testPositionAbs [

	self read: 'position_abs' from: 'position_abs.bin'.
	self value: 'index_offset' is: '32'.
	self value: 'index.entry' is: '"foo"'
]

{ #category : 'tests' }
KSOfficialTest >> testPositionInSeq [

	self read: 'position_in_seq' from: 'position_in_seq.bin'.
	self value: 'numbers' is: '[0 + 1, 2, 3]'
]

{ #category : 'tests' }
KSOfficialTest >> testPositionToEnd [

	self read: 'position_to_end' from: 'position_to_end.bin'.
	self value: 'index.foo' is: '66'.
	self value: 'index.bar' is: '4660'
]

{ #category : 'tests' }
KSOfficialTest >> testProcessBytesPadTerm [

	self read: 'process_bytes_pad_term' from: 'str_pad_term.bin'.
	self value: 'str_pad' is: '[0x66, 0x61, 0x67, 0x24]'.
	self value: 'str_term' is: '[0x66, 0x61, 0x67, 0x27, 0x73, 0x7a, 0x7a]'.
	self value: 'str_term_and_pad' is: '[0x66, 0x61, 0x67, 0x3e, 0x3e, 0x3e, 0x26, 0x77, 0x74, 0x67, 0x3e, 0x3e, 0x3e]'.
	self value: 'str_term_include' is: '[0x66, 0x61, 0x67, 0x21, 0x77, 0x74, 0x6f, 0x55]'
]

{ #category : 'tests' }
KSOfficialTest >> testProcessCoerceBytes [

	self read: 'process_coerce_bytes' from: 'process_coerce_bytes.bin'.
	self value: 'records[0].flag' is: '0'.
	self value: 'records[0].buf' is: '[0x41, 0x41, 0x41, 0x41]'.
	self value: 'records[1].flag' is: '1'.
	self value: 'records[1].buf' is: '[0x42, 0x42, 0x42, 0x42]'
]

{ #category : 'tests' }
KSOfficialTest >> testProcessCoerceSwitch [

	self read: 'process_coerce_switch' from: 'process_coerce_switch.bin'.
	self value: 'buf_type' is: '0'.
	self value: 'flag' is: '0'.
	self value: 'buf.as<process_coerce_switch::foo>.bar' is: '[0x41, 0x41, 0x41, 0x41]'
]

{ #category : 'tests' }
KSOfficialTest >> testProcessCoerceUsertype1 [

	self read: 'process_coerce_usertype1' from: 'process_coerce_bytes.bin'.
	self value: 'records[0].flag' is: '0'.
	self value: 'records[0].buf.value' is: '1094795585'.
	self value: 'records[1].flag' is: '1'.
	self value: 'records[1].buf.value' is: '1111638594'
]

{ #category : 'tests' }
KSOfficialTest >> testProcessCoerceUsertype2 [

	self read: 'process_coerce_usertype2' from: 'process_coerce_bytes.bin'.
	self value: 'records[0].flag' is: '0'.
	self value: 'records[0].buf.value' is: '1094795585'.
	self value: 'records[1].flag' is: '1'.
	self value: 'records[1].buf.value' is: '1111638594'
]

{ #category : 'tests' }
KSOfficialTest >> testProcessCustom [

	self read: 'process_custom' from: 'process_rotate.bin'.
	self value: 'buf1' is: '[0x10, 0xb3, 0x94, 0x94, 0xf4]'.
	self value: 'buf2' is: '[0x5f, 0xba, 0x7b, 0x93, 0x63, 0x23, 0x5f]'.
	self value: 'buf3' is: '[0x29, 0x33, 0xb1, 0x38, 0xb1]'
]

{ #category : 'tests' }
KSOfficialTest >> testProcessCustomNoArgs [

	self read: 'process_custom_no_args' from: 'process_rotate.bin'.
	self value: 'buf' is: '[0x5f, 0x09, 0xac, 0x8d, 0x8d, 0xed, 0x5f]'
]

{ #category : 'tests' }
KSOfficialTest >> testProcessRepeatBytes [

	self read: 'process_repeat_bytes' from: 'process_xor_4.bin'.
	self value: 'bufs[0]' is: '[0x72, 0x25, 0x3d, 0x8a, 0x14]'.
	self value: 'bufs[1]' is: '[0x4a, 0x52, 0xaa, 0x10, 0x44]'
]

{ #category : 'tests' }
KSOfficialTest >> testProcessRepeatUsertype [

	self read: 'process_repeat_usertype' from: 'process_xor_4.bin'.
	self value: 'blocks[0].a' is: '-1975704206'.
	self value: 'blocks[0].b' is: '20'.
	self value: 'blocks[1].a' is: '279597642'.
	self value: 'blocks[1].b' is: '68'
]

{ #category : 'tests' }
KSOfficialTest >> testProcessRepeatUsertypeDynargCustom [

	self read: 'process_repeat_usertype_dynarg_custom' from: 'process_rotate.bin'.
	self value: 'blocks[0].a' is: '2290657028'.
	self value: 'blocks[1].a' is: '2057999057'.
	self value: 'blocks_b.dummy' is: '1'.
	self value: 'blocks_b.blocks_0_b' is: '232'.
	self value: 'blocks_b.blocks_1_b' is: '58'
]

{ #category : 'tests' }
KSOfficialTest >> testProcessRepeatUsertypeDynargRotate [

	self read: 'process_repeat_usertype_dynarg_rotate' from: 'process_rotate.bin'.
	self value: 'blocks_rol[0].a' is: '25928'.
	self value: 'blocks_rol[1].a' is: '46902'.
	self value: 'blocks_ror[0].a' is: '29295'.
	self value: 'blocks_ror[1].a' is: '16584'.
	self value: 'blocks_ror[2].a' is: '22810'.
	self value: 'blocks_b.dummy' is: '178'.
	self value: 'blocks_b.blocks_rol_0_b' is: '108'.
	self value: 'blocks_b.blocks_rol_1_b' is: '234'.
	self value: 'blocks_b.blocks_ror_0_b' is: '108'.
	self value: 'blocks_b.blocks_ror_1_b' is: '138'.
	self value: 'blocks_b.blocks_ror_2_b' is: '156'
]

{ #category : 'tests' }
KSOfficialTest >> testProcessRepeatUsertypeDynargXor [

	self read: 'process_repeat_usertype_dynarg_xor' from: 'process_xor_4.bin'.
	self value: 'blocks[0].a' is: '2319263090'.
	self value: 'blocks[1].a' is: '263540053'.
	self value: 'blocks_b.dummy' is: '209'.
	self value: 'blocks_b.blocks_0_b' is: '20'.
	self value: 'blocks_b.blocks_1_b' is: '91'
]

{ #category : 'tests' }
KSOfficialTest >> testProcessRotate [

	self read: 'process_rotate' from: 'process_rotate.bin'.
	self value: 'buf1' is: '[0x48, 0x65, 0x6c, 0x6c, 0x6f]'.
	self value: 'buf2' is: '[0x57, 0x6f, 0x72, 0x6c, 0x64]'.
	self value: 'buf3' is: '[0x54, 0x68, 0x65, 0x72, 0x65]'
]

{ #category : 'tests' }
KSOfficialTest >> testProcessStructPadTerm [

	self read: 'process_struct_pad_term' from: 'str_pad_term.bin'.
	self value: 'str_pad.value' is: '[0x66, 0x61, 0x67, 0x24]'.
	self value: 'str_term.value' is: '[0x66, 0x61, 0x67, 0x27, 0x73, 0x7a, 0x7a]'.
	self value: 'str_term_and_pad.value' is: '[0x66, 0x61, 0x67, 0x3e, 0x3e, 0x3e, 0x26, 0x77, 0x74, 0x67, 0x3e, 0x3e, 0x3e]'.
	self value: 'str_term_include.value' is: '[0x66, 0x61, 0x67, 0x21, 0x77, 0x74, 0x6f, 0x55]'
]

{ #category : 'tests' }
KSOfficialTest >> testProcessTermStruct [

	self read: 'process_term_struct' from: 'term_strz.bin'.
	self value: 's1.value' is: '[0x46, 0x4f, 0x4f]'.
	self value: 's2.value' is: '[0x42, 0x41, 0x52]'.
	self value: 's3.value' is: '[0x5c, 0x42, 0x41, 0x5a, 0x20]'
]

{ #category : 'tests' }
KSOfficialTest >> testProcessToUser [

	self read: 'process_to_user' from: 'process_rotate.bin'.
	self value: 'buf1.str' is: '"Hello"'
]

{ #category : 'tests' }
KSOfficialTest >> testProcessXor4Const [

	self read: 'process_xor4_const' from: 'process_xor_4.bin'.
	self value: 'key' is: '[0xec, 0xbb, 0xa3, 0x14]'.
	self value: 'buf' is: '[0x66, 0x6f, 0x6f, 0x20, 0x62, 0x61, 0x72]'
]

{ #category : 'tests' }
KSOfficialTest >> testProcessXor4Value [

	self read: 'process_xor4_value' from: 'process_xor_4.bin'.
	self value: 'key' is: '[0xec, 0xbb, 0xa3, 0x14]'.
	self value: 'buf' is: '[0x66, 0x6f, 0x6f, 0x20, 0x62, 0x61, 0x72]'
]

{ #category : 'tests' }
KSOfficialTest >> testProcessXorConst [

	self read: 'process_xor_const' from: 'process_xor_1.bin'.
	self value: 'key' is: '255'.
	self value: 'buf' is: '[0x66, 0x6f, 0x6f, 0x20, 0x62, 0x61, 0x72]'
]

{ #category : 'tests' }
KSOfficialTest >> testProcessXorValue [

	self read: 'process_xor_value' from: 'process_xor_1.bin'.
	self value: 'key' is: '255'.
	self value: 'buf' is: '[0x66, 0x6f, 0x6f, 0x20, 0x62, 0x61, 0x72]'
]

{ #category : 'tests' }
KSOfficialTest >> testRecursiveOne [

	self read: 'recursive_one' from: 'fixed_struct.bin'.
	self value: 'one' is: '80'.
	self value: 'next.as<recursive_one>.one' is: '65'.
	self value: 'next.as<recursive_one>.next.as<recursive_one>.one' is: '67'.
	self value: 'next.as<recursive_one>.next.as<recursive_one>.next.as<recursive_one::fini>.finisher' is: '11595'
]

{ #category : 'tests' }
KSOfficialTest >> testRepeatEosBitsB1 [

	self read: 'repeat_eos_bits_b1' from: 'enum_negative.bin'.
	self value: 'bits.size' is: '16'.
	self value: 'bits[0]' is: 'true'.
	self value: 'bits[1]' is: 'true'.
	self value: 'bits[2]' is: 'true'.
	self value: 'bits[3]' is: 'true'.
	self value: 'bits[4]' is: 'true'.
	self value: 'bits[5]' is: 'true'.
	self value: 'bits[6]' is: 'true'.
	self value: 'bits[7]' is: 'true'.
	self value: 'bits[8]' is: 'false'.
	self value: 'bits[9]' is: 'false'.
	self value: 'bits[10]' is: 'false'.
	self value: 'bits[11]' is: 'false'.
	self value: 'bits[12]' is: 'false'.
	self value: 'bits[13]' is: 'false'.
	self value: 'bits[14]' is: 'false'.
	self value: 'bits[15]' is: 'true'
]

{ #category : 'tests' }
KSOfficialTest >> testRepeatEosBitsB4 [

	self read: 'repeat_eos_bits_b4' from: 'enum_negative.bin'.
	self value: 'nibbles.size' is: '4'.
	self value: 'nibbles[0]' is: '15'.
	self value: 'nibbles[1]' is: '15'.
	self value: 'nibbles[2]' is: '0'.
	self value: 'nibbles[3]' is: '1'
]

{ #category : 'tests' }
KSOfficialTest >> testRepeatEosBytes [

	self read: 'repeat_eos_bytes' from: 'repeat_until_process.bin'.
	self value: 'records.size' is: '3'.
	self value: 'records[0]' is: '[0xe8, 0xba, 0xaa, 0xaa, 0xaa]'.
	self value: 'records[1]' is: '[0xfa, 0x9e, 0xb8, 0xaa, 0xaa]'.
	self value: 'records[2]' is: '[0xaa, 0x55, 0x55, 0x55, 0x55]'
]

{ #category : 'tests' }
KSOfficialTest >> testRepeatEosBytesPad [

	self read: 'repeat_eos_bytes_pad' from: 'repeat_until_process.bin'.
	self value: 'records.size' is: '3'.
	self value: 'records[0]' is: '[0xe8, 0xba]'.
	self value: 'records[1]' is: '[0xfa, 0x9e, 0xb8]'.
	self value: 'records[2]' is: '[0xaa, 0x55, 0x55, 0x55, 0x55]'
]

{ #category : 'tests' }
KSOfficialTest >> testRepeatEosBytesPadTerm [

	self read: 'repeat_eos_bytes_pad_term' from: 'repeat_until_process.bin'.
	self value: 'records.size' is: '3'.
	self value: 'records[0]' is: '[0xe8, 0xba]'.
	self value: 'records[1]' is: '[0xfa, 0x9e, 0xb8]'.
	self value: 'records[2]' is: '[0xaa, 0x55]'
]

{ #category : 'tests' }
KSOfficialTest >> testRepeatEosStruct [

	self read: 'repeat_eos_struct' from: 'repeat_eos_struct.bin'.
	self value: 'chunks.size' is: '2'.
	self value: 'chunks[0].offset' is: '0'.
	self value: 'chunks[0].len' is: '66'.
	self value: 'chunks[1].offset' is: '66'.
	self value: 'chunks[1].len' is: '2069'
]

{ #category : 'tests' }
KSOfficialTest >> testRepeatEosTermBytes [

	self read: 'repeat_eos_term_bytes' from: 'process_rotate.bin'.
	self value: 'records.size' is: '2'.
	self value: 'records[0]' is: '[0x09, 0xac, 0x8d, 0x8d, 0xed, 0xba, 0x7b, 0x93, 0x63, 0x23, 0x01, 0x2a, 0x34, 0xb2]'.
	self value: 'records[1]' is: '[0x39, 0xb2]'
]

{ #category : 'tests' }
KSOfficialTest >> testRepeatEosTermStruct [

	self read: 'repeat_eos_term_struct' from: 'process_rotate.bin'.
	self value: 'records.size' is: '2'.
	self value: 'records[0].value' is: '[0x09, 0xac, 0x8d, 0x8d, 0xed, 0xba, 0x7b, 0x93, 0x63, 0x23, 0x01, 0x2a, 0x34, 0xb2]'.
	self value: 'records[1].value' is: '[0x39, 0xb2]'
]

{ #category : 'tests' }
KSOfficialTest >> testRepeatEosU4 [

	self read: 'repeat_eos_u4' from: 'repeat_eos_struct.bin'.
	self value: 'numbers.size' is: '4'.
	self value: 'numbers[0]' is: '0'.
	self value: 'numbers[1]' is: '66'.
	self value: 'numbers[2]' is: '66'.
	self value: 'numbers[3]' is: '2069'
]

{ #category : 'tests' }
KSOfficialTest >> testRepeatNBytes [

	self read: 'repeat_n_bytes' from: 'repeat_until_process.bin'.
	self value: 'records.size' is: '3'.
	self value: 'records[0]' is: '[0xe8, 0xba, 0xaa, 0xaa, 0xaa]'.
	self value: 'records[1]' is: '[0xfa, 0x9e, 0xb8, 0xaa, 0xaa]'.
	self value: 'records[2]' is: '[0xaa, 0x55, 0x55, 0x55, 0x55]'
]

{ #category : 'tests' }
KSOfficialTest >> testRepeatNBytesPad [

	self read: 'repeat_n_bytes_pad' from: 'repeat_until_process.bin'.
	self value: 'records.size' is: '3'.
	self value: 'records[0]' is: '[0xe8, 0xba]'.
	self value: 'records[1]' is: '[0xfa, 0x9e, 0xb8]'.
	self value: 'records[2]' is: '[0xaa, 0x55, 0x55, 0x55, 0x55]'
]

{ #category : 'tests' }
KSOfficialTest >> testRepeatNBytesPadTerm [

	self read: 'repeat_n_bytes_pad_term' from: 'repeat_until_process.bin'.
	self value: 'records.size' is: '3'.
	self value: 'records[0]' is: '[0xe8, 0xba]'.
	self value: 'records[1]' is: '[0xfa, 0x9e, 0xb8]'.
	self value: 'records[2]' is: '[0xaa, 0x55]'
]

{ #category : 'tests' }
KSOfficialTest >> testRepeatNStruct [

	self read: 'repeat_n_struct' from: 'repeat_n_struct.bin'.
	self value: 'chunks.size' is: '2'.
	self value: 'chunks[0].offset' is: '16'.
	self value: 'chunks[0].len' is: '8312'.
	self value: 'chunks[1].offset' is: '8328'.
	self value: 'chunks[1].len' is: '15'
]

{ #category : 'tests' }
KSOfficialTest >> testRepeatNStrz [

	self read: 'repeat_n_strz' from: 'repeat_n_strz.bin'.
	self value: 'qty' is: '2'.
	self value: 'lines' is: '["foo", "bar"]'
]

{ #category : 'tests' }
KSOfficialTest >> testRepeatNStrzDouble [

	self read: 'repeat_n_strz_double' from: 'repeat_n_strz.bin'.
	self value: 'qty' is: '2'.
	self value: 'lines1' is: '["foo"]'.
	self value: 'lines2' is: '["bar"]'
]

{ #category : 'tests' }
KSOfficialTest >> testRepeatNTermBytes [

	self read: 'repeat_n_term_bytes' from: 'repeat_until_process.bin'.
	self value: 'records1.size' is: '2'.
	self value: 'records1[0]' is: '[0xe8, 0xba]'.
	self value: 'records1[1]' is: '[].as<bytes>'.
	self value: 'records2.size' is: '2'.
	self value: 'records2[0]' is: '[0xaa]'.
	self value: 'records2[1]' is: '[0xfa, 0x9e, 0xb8, 0xaa]'.
	self value: 'records3.size' is: '2'.
	self value: 'records3[0]' is: '[0xaa, 0xaa]'.
	self value: 'records3[1]' is: '[].as<bytes>'
]

{ #category : 'tests' }
KSOfficialTest >> testRepeatNTermStruct [

	self read: 'repeat_n_term_struct' from: 'repeat_until_process.bin'.
	self value: 'records1.size' is: '2'.
	self value: 'records1[0].value' is: '[0xe8, 0xba]'.
	self value: 'records1[1].value' is: '[].as<bytes>'.
	self value: 'records2.size' is: '2'.
	self value: 'records2[0].value' is: '[0xaa]'.
	self value: 'records2[1].value' is: '[0xfa, 0x9e, 0xb8, 0xaa]'.
	self value: 'records3.size' is: '2'.
	self value: 'records3[0].value' is: '[0xaa, 0xaa]'.
	self value: 'records3[1].value' is: '[].as<bytes>'
]

{ #category : 'tests' }
KSOfficialTest >> testRepeatUntilBytes [

	self read: 'repeat_until_bytes' from: 'repeat_until_process.bin'.
	self value: 'records.size' is: '3'.
	self value: 'records[0]' is: '[0xe8, 0xba, 0xaa, 0xaa, 0xaa]'.
	self value: 'records[1]' is: '[0xfa, 0x9e, 0xb8, 0xaa, 0xaa]'.
	self value: 'records[2]' is: '[0xaa, 0x55, 0x55, 0x55, 0x55]'
]

{ #category : 'tests' }
KSOfficialTest >> testRepeatUntilBytesPad [

	self read: 'repeat_until_bytes_pad' from: 'repeat_until_process.bin'.
	self value: 'records.size' is: '3'.
	self value: 'records[0]' is: '[0xe8, 0xba]'.
	self value: 'records[1]' is: '[0xfa, 0x9e, 0xb8]'.
	self value: 'records[2]' is: '[0xaa, 0x55, 0x55, 0x55, 0x55]'
]

{ #category : 'tests' }
KSOfficialTest >> testRepeatUntilBytesPadTerm [

	self read: 'repeat_until_bytes_pad_term' from: 'repeat_until_process.bin'.
	self value: 'records.size' is: '3'.
	self value: 'records[0]' is: '[0xe8, 0xba]'.
	self value: 'records[1]' is: '[0xfa, 0x9e, 0xb8]'.
	self value: 'records[2]' is: '[0xaa, 0x55]'
]

{ #category : 'tests' }
KSOfficialTest >> testRepeatUntilCalcArrayType [

	self read: 'repeat_until_calc_array_type' from: 'repeat_until_process.bin'.
	self value: 'records.size' is: '3'.
	self value: 'records[0].marker' is: '232'.
	self value: 'records[0].body' is: '2863311546'.
	self value: 'records[1].marker' is: '250'.
	self value: 'records[1].body' is: '2863315102'.
	self value: 'records[2].marker' is: '170'.
	self value: 'records[2].body' is: '1431655765'
]

{ #category : 'tests' }
KSOfficialTest >> testRepeatUntilComplex [

	self read: 'repeat_until_complex' from: 'repeat_until_complex.bin'.
	self value: 'first.size' is: '3'.
	self value: 'first[0].count' is: '4'.
	self value: 'first[0].values' is: '[0 + 1, 2, 3, 4]'.
	self value: 'first[1].count' is: '2'.
	self value: 'first[1].values' is: '[0 + 1, 2]'.
	self value: 'first[2].count' is: '0'.
	self value: 'second.size' is: '4'.
	self value: 'second[0].count' is: '6'.
	self value: 'second[0].values' is: '[0 + 1, 2, 3, 4, 5, 6]'.
	self value: 'second[1].count' is: '3'.
	self value: 'second[1].values' is: '[0 + 1, 2, 3]'.
	self value: 'second[2].count' is: '4'.
	self value: 'second[2].values' is: '[0 + 1, 2, 3, 4]'.
	self value: 'second[3].count' is: '0'.
	self value: 'third' is: '[0 + 102, 111, 111, 98, 97, 114, 0]'
]

{ #category : 'tests' }
KSOfficialTest >> testRepeatUntilS4 [

	self read: 'repeat_until_s4' from: 'repeat_until_s4.bin'.
	self value: 'entries' is: '[0x42, 0x1337, -251658241, -1]'.
	self value: 'afterall' is: '"foobar"'
]

{ #category : 'tests' }
KSOfficialTest >> testRepeatUntilSized [

	self read: 'repeat_until_sized' from: 'repeat_until_process.bin'.
	self value: 'records.size' is: '3'.
	self value: 'records[0].marker' is: '232'.
	self value: 'records[0].body' is: '2863311546'.
	self value: 'records[1].marker' is: '250'.
	self value: 'records[1].body' is: '2863315102'.
	self value: 'records[2].marker' is: '170'.
	self value: 'records[2].body' is: '1431655765'
]

{ #category : 'tests' }
KSOfficialTest >> testRepeatUntilTermBytes [

	self read: 'repeat_until_term_bytes' from: 'repeat_until_process.bin'.
	self value: 'records1.size' is: '2'.
	self value: 'records1[0]' is: '[0xe8, 0xba]'.
	self value: 'records1[1]' is: '[].as<bytes>'.
	self value: 'records2.size' is: '2'.
	self value: 'records2[0]' is: '[0xaa]'.
	self value: 'records2[1]' is: '[0xfa, 0x9e, 0xb8, 0xaa]'.
	self value: 'records3.size' is: '2'.
	self value: 'records3[0]' is: '[0xaa, 0xaa]'.
	self value: 'records3[1]' is: '[].as<bytes>'
]

{ #category : 'tests' }
KSOfficialTest >> testRepeatUntilTermStruct [

	self read: 'repeat_until_term_struct' from: 'repeat_until_process.bin'.
	self value: 'records1.size' is: '2'.
	self value: 'records1[0].value' is: '[0xe8, 0xba]'.
	self value: 'records1[1].value' is: '[].as<bytes>'.
	self value: 'records2.size' is: '2'.
	self value: 'records2[0].value' is: '[0xaa]'.
	self value: 'records2[1].value' is: '[0xfa, 0x9e, 0xb8, 0xaa]'.
	self value: 'records3.size' is: '2'.
	self value: 'records3[0].value' is: '[0xaa, 0xaa]'.
	self value: 'records3[1].value' is: '[].as<bytes>'
]

{ #category : 'tests' }
KSOfficialTest >> testStrEncodings [

	self read: 'str_encodings' from: 'str_encodings.bin'.
	self value: 'str1' is: '"Some ASCII"'.
	self value: 'str2' is: '"こんにちは"'.
	self value: 'str3' is: '"こんにちは"'.
	self value: 'str4' is: '"░▒▓"'
]

{ #category : 'tests' }
KSOfficialTest >> testStrEncodingsDefault [

	self read: 'str_encodings_default' from: 'str_encodings.bin'.
	self value: 'str1' is: '"Some ASCII"'.
	self value: 'rest.str2' is: '"こんにちは"'.
	self value: 'rest.str3' is: '"こんにちは"'.
	self value: 'rest.str4' is: '"░▒▓"'
]

{ #category : 'tests' }
KSOfficialTest >> testStrEncodingsEscapingEnc [

	self read: 'str_encodings_escaping_enc' from: 'str_encodings.bin'
]

{ #category : 'tests' }
KSOfficialTest >> testStrEncodingsEscapingToS [

	self read: 'str_encodings_escaping_to_s' from: 'str_encodings.bin'
]

{ #category : 'tests' }
KSOfficialTest >> testStrEncodingsUtf16 [

	self read: 'str_encodings_utf16' from: 'str_encodings_utf16.bin'.
	self value: 'len_be' is: '12'.
	self value: 'be_bom_removed.bom' is: '65279'.
	self value: 'be_bom_removed.str' is: '"こんにちは"'.
	self value: 'len_le' is: '12'.
	self value: 'le_bom_removed.bom' is: '65279'.
	self value: 'le_bom_removed.str' is: '"こんにちは"'
]

{ #category : 'tests' }
KSOfficialTest >> testStrEos [

	self read: 'str_eos' from: 'term_strz.bin'.
	self value: 'str' is: '"foo|bar|baz@"'
]

{ #category : 'tests' }
KSOfficialTest >> testStrEosPadTerm [

	self read: 'str_eos_pad_term' from: 'str_pad_term.bin'.
	self value: 'str_pad.value' is: '"str1"'.
	self value: 'str_term.value' is: '"str2foo"'.
	self value: 'str_term_and_pad.value' is: '"str+++3bar+++"'.
	self value: 'str_term_include.value' is: '"str4baz@"'
]

{ #category : 'tests' }
KSOfficialTest >> testStrEosPadTermEmpty [

	self read: 'str_eos_pad_term_empty' from: 'str_pad_term_empty.bin'.
	self value: 'str_pad.value' is: '""'.
	self value: 'str_term.value' is: '""'.
	self value: 'str_term_and_pad.value' is: '""'.
	self value: 'str_term_include.value' is: '"@"'
]

{ #category : 'tests' }
KSOfficialTest >> testStrEosPadTermEqual [

	self read: 'str_eos_pad_term_equal' from: 'str_pad_term.bin'.
	self value: 's1.value' is: '"str1"'.
	self value: 's2.value' is: '"str2foo@"'.
	self value: 's3.value' is: '"str"'.
	self value: 's4.value' is: '"str4baz@."'
]

{ #category : 'tests' }
KSOfficialTest >> testStrLiterals [

	self load: 'str_literals'
]

{ #category : 'tests' }
KSOfficialTest >> testStrLiterals2 [

	self read: 'str_literals2' from: 'fixed_struct.bin'.
	self value: 'dollar1' is: '"$foo"'.
	self value: 'dollar2' is: '"${foo}"'.
	self value: 'hash' is: '"#{foo}"'.
	self value: 'at_sign' is: '"@foo"'
]

{ #category : 'tests' }
KSOfficialTest >> testStrLiteralsLatin1 [

	self read: 'str_literals_latin1' from: 'str_literals_latin1.bin'.
	self value: 'parsed_eq_literal' is: 'true'
]

{ #category : 'tests' }
KSOfficialTest >> testStrPadTerm [

	self read: 'str_pad_term' from: 'str_pad_term.bin'.
	self value: 'str_pad' is: '"str1"'.
	self value: 'str_term' is: '"str2foo"'.
	self value: 'str_term_and_pad' is: '"str+++3bar+++"'.
	self value: 'str_term_include' is: '"str4baz@"'
]

{ #category : 'tests' }
KSOfficialTest >> testStrPadTermEmpty [

	self read: 'str_pad_term_empty' from: 'str_pad_term_empty.bin'.
	self value: 'str_pad' is: '""'.
	self value: 'str_term' is: '""'.
	self value: 'str_term_and_pad' is: '""'.
	self value: 'str_term_include' is: '"@"'
]

{ #category : 'tests' }
KSOfficialTest >> testStrPadTermEqual [

	self read: 'str_pad_term_equal' from: 'str_pad_term.bin'.
	self value: 's1' is: '"str1"'.
	self value: 's2' is: '"str2foo@"'.
	self value: 's3' is: '"str"'.
	self value: 's4' is: '"str4baz@."'
]

{ #category : 'tests' }
KSOfficialTest >> testStrPadTermRoundtrip [

	self read: 'str_pad_term_roundtrip' from: 'str_pad_term.bin'.
	self value: 'str_pad' is: '"str1"'.
	self value: 'str_term' is: '"str2foo"'.
	self value: 'str_term_and_pad' is: '"str+++3bar+++"'.
	self value: 'str_term_include' is: '"str4baz@"'
]

{ #category : 'tests' }
KSOfficialTest >> testStrPadTermUtf16 [

	self read: 'str_pad_term_utf16' from: 'str_pad_term_utf16.bin'.
	self value: 'str_term' is: '"aȀb"'.
	self value: 'str_term_include' is: '"cȀd\u0000"'.
	self value: 'str_term_and_pad' is: '"eȀf"'
]

{ #category : 'tests' }
KSOfficialTest >> testStrPadTermZeroSize [

	self read: 'str_pad_term_zero_size' from: 'enum_negative.bin'.
	self value: 'str_pad' is: '""'.
	self value: 'str_term' is: '""'.
	self value: 'str_term_and_pad' is: '""'.
	self value: 'str_term_include' is: '""'
]

{ #category : 'tests' }
KSOfficialTest >> testStructPadTerm [

	self read: 'struct_pad_term' from: 'str_pad_term.bin'.
	self value: 'str_pad.value' is: '[0x73, 0x74, 0x72, 0x31]'.
	self value: 'str_term.value' is: '[0x73, 0x74, 0x72, 0x32, 0x66, 0x6f, 0x6f]'.
	self value: 'str_term_and_pad.value' is: '[0x73, 0x74, 0x72, 0x2b, 0x2b, 0x2b, 0x33, 0x62, 0x61, 0x72, 0x2b, 0x2b, 0x2b]'.
	self value: 'str_term_include.value' is: '[0x73, 0x74, 0x72, 0x34, 0x62, 0x61, 0x7a, 0x40]'
]

{ #category : 'tests' }
KSOfficialTest >> testStructPadTermEqual [

	self read: 'struct_pad_term_equal' from: 'str_pad_term.bin'.
	self value: 's1.value' is: '[0x73, 0x74, 0x72, 0x31]'.
	self value: 's2.value' is: '[0x73, 0x74, 0x72, 0x32, 0x66, 0x6f, 0x6f, 0x40]'.
	self value: 's3.value' is: '[0x73, 0x74, 0x72]'.
	self value: 's4.value' is: '[0x73, 0x74, 0x72, 0x34, 0x62, 0x61, 0x7a, 0x40, 0x2e]'
]

{ #category : 'tests' }
KSOfficialTest >> testSwitchBytearray [

	self read: 'switch_bytearray' from: 'switch_opcodes.bin'.
	self value: 'opcodes.size' is: '4'.
	self value: 'opcodes[0].code' is: '[83]'.
	self value: 'opcodes[0].body.as<switch_bytearray::opcode::strval>.value' is: '"foobar"'.
	self value: 'opcodes[1].code' is: '[73]'.
	self value: 'opcodes[1].body.as<switch_bytearray::opcode::intval>.value' is: '66'.
	self value: 'opcodes[2].code' is: '[73]'.
	self value: 'opcodes[2].body.as<switch_bytearray::opcode::intval>.value' is: '55'.
	self value: 'opcodes[3].code' is: '[83]'.
	self value: 'opcodes[3].body.as<switch_bytearray::opcode::strval>.value' is: '""'
]

{ #category : 'tests' }
KSOfficialTest >> testSwitchCast [

	self load: 'switch_cast'
]

{ #category : 'tests' }
KSOfficialTest >> testSwitchElseOnly [

	self read: 'switch_else_only' from: 'switch_opcodes.bin'.
	self value: 'opcode' is: '83'.
	self value: 'prim_byte' is: '102'.
	self value: 'ut.value' is: '[0x72, 0x00, 0x49, 0x42]'
]

{ #category : 'tests' }
KSOfficialTest >> testSwitchIntegers [

	self read: 'switch_integers' from: 'switch_integers.bin'.
	self value: 'opcodes.size' is: '4'.
	self value: 'opcodes[0].code' is: '1'.
	self value: 'opcodes[0].body' is: '7'.
	self value: 'opcodes[1].code' is: '2'.
	self value: 'opcodes[1].body' is: '16448'.
	self value: 'opcodes[2].code' is: '4'.
	self value: 'opcodes[2].body' is: '4919'.
	self value: 'opcodes[3].code' is: '8'.
	self value: 'opcodes[3].body' is: '4919'
]

{ #category : 'tests' }
KSOfficialTest >> testSwitchIntegers2 [

	self read: 'switch_integers2' from: 'switch_integers.bin'.
	self value: 'code' is: '1'.
	self value: 'len' is: '7'.
	self value: 'ham' is: '[0x02, 0x40, 0x40, 0x04, 0x37, 0x13, 0x00]'.
	self value: 'padding' is: '0'.
	self value: 'len_mod_str' is: '"13"'
]

{ #category : 'tests' }
KSOfficialTest >> testSwitchManualEnum [

	self read: 'switch_manual_enum' from: 'switch_opcodes.bin'.
	self value: 'opcodes.size' is: '4'.
	self value: 'opcodes[0].code' is: 'switch_manual_enum::opcode::code_enum::strval'.
	self value: 'opcodes[0].body.as<switch_manual_enum::opcode::strval>.value' is: '"foobar"'.
	self value: 'opcodes[1].code' is: 'switch_manual_enum::opcode::code_enum::intval'.
	self value: 'opcodes[1].body.as<switch_manual_enum::opcode::intval>.value' is: '66'.
	self value: 'opcodes[2].code' is: 'switch_manual_enum::opcode::code_enum::intval'.
	self value: 'opcodes[2].body.as<switch_manual_enum::opcode::intval>.value' is: '55'.
	self value: 'opcodes[3].code' is: 'switch_manual_enum::opcode::code_enum::strval'.
	self value: 'opcodes[3].body.as<switch_manual_enum::opcode::strval>.value' is: '""'
]

{ #category : 'tests' }
KSOfficialTest >> testSwitchManualEnumInvalid [

	self read: 'switch_manual_enum_invalid' from: 'enum_negative.bin'.
	self value: 'opcodes.size' is: '2'.
	self value: 'opcodes[0].code' is: '255'.
	self value: 'opcodes[0].body' is: 'null'.
	self value: 'opcodes[1].code' is: 'switch_manual_enum_invalid::opcode::code_enum::foo'.
	self value: 'opcodes[1].body' is: 'null'
]

{ #category : 'tests' }
KSOfficialTest >> testSwitchManualEnumInvalidElse [

	self read: 'switch_manual_enum_invalid_else' from: 'enum_negative.bin'.
	self value: 'opcodes.size' is: '2'.
	self value: 'opcodes[0].code' is: '255'.
	self value: 'opcodes[0].body.as<switch_manual_enum_invalid_else::opcode::defval>.value' is: '123'.
	self value: 'opcodes[1].code' is: 'switch_manual_enum_invalid_else::opcode::code_enum::foo'.
	self value: 'opcodes[1].body.as<switch_manual_enum_invalid_else::opcode::defval>.value' is: '123'
]

{ #category : 'tests' }
KSOfficialTest >> testSwitchManualInt [

	self read: 'switch_manual_int' from: 'switch_opcodes.bin'.
	self value: 'opcodes.size' is: '4'.
	self value: 'opcodes[0].code' is: '83'.
	self value: 'opcodes[0].body.as<switch_manual_int::opcode::strval>.value' is: '"foobar"'.
	self value: 'opcodes[1].code' is: '73'.
	self value: 'opcodes[1].body.as<switch_manual_int::opcode::intval>.value' is: '66'.
	self value: 'opcodes[2].code' is: '73'.
	self value: 'opcodes[2].body.as<switch_manual_int::opcode::intval>.value' is: '55'.
	self value: 'opcodes[3].code' is: '83'.
	self value: 'opcodes[3].body.as<switch_manual_int::opcode::strval>.value' is: '""'
]

{ #category : 'tests' }
KSOfficialTest >> testSwitchManualIntElse [

	self read: 'switch_manual_int_else' from: 'switch_opcodes2.bin'.
	self value: 'opcodes.size' is: '4'.
	self value: 'opcodes[0].code' is: '83'.
	self value: 'opcodes[0].body.as<switch_manual_int_else::opcode::strval>.value' is: '"foo"'.
	self value: 'opcodes[1].code' is: '88'.
	self value: 'opcodes[1].body.as<switch_manual_int_else::opcode::noneval>.filler' is: '66'.
	self value: 'opcodes[2].code' is: '89'.
	self value: 'opcodes[2].body.as<switch_manual_int_else::opcode::noneval>.filler' is: '51966'.
	self value: 'opcodes[3].code' is: '73'.
	self value: 'opcodes[3].body.as<switch_manual_int_else::opcode::intval>.value' is: '7'
]

{ #category : 'tests' }
KSOfficialTest >> testSwitchManualIntSize [

	self read: 'switch_manual_int_size' from: 'switch_tlv.bin'.
	self value: 'chunks.size' is: '4'.
	self value: 'chunks[0].code' is: '17'.
	self value: 'chunks[0].body.as<switch_manual_int_size::chunk::chunk_meta>.title' is: '"Stuff"'.
	self value: 'chunks[0].body.as<switch_manual_int_size::chunk::chunk_meta>.author' is: '"Me"'.
	self value: 'chunks[1].code' is: '34'.
	self value: 'chunks[1].body.as<switch_manual_int_size::chunk::chunk_dir>.entries' is: '[''AAAA'', ''BBBB'', ''CCCC'']'.
	self value: 'chunks[2].code' is: '51'.
	self value: 'chunks[2].body.as<bytes>' is: '[0x10, 0x20, 0x30, 0x40, 0x50, 0x60, 0x70, 0x80].as<bytes>'.
	self value: 'chunks[3].code' is: '255'.
	self value: 'chunks[3].body.as<bytes>' is: '[].as<bytes>'
]

{ #category : 'tests' }
KSOfficialTest >> testSwitchManualIntSizeElse [

	self read: 'switch_manual_int_size_else' from: 'switch_tlv.bin'.
	self value: 'chunks.size' is: '4'.
	self value: 'chunks[0].code' is: '17'.
	self value: 'chunks[0].body.as<switch_manual_int_size_else::chunk::chunk_meta>.title' is: '"Stuff"'.
	self value: 'chunks[0].body.as<switch_manual_int_size_else::chunk::chunk_meta>.author' is: '"Me"'.
	self value: 'chunks[1].code' is: '34'.
	self value: 'chunks[1].body.as<switch_manual_int_size_else::chunk::chunk_dir>.entries' is: '["AAAA", "BBBB", "CCCC"]'.
	self value: 'chunks[2].code' is: '51'.
	self
		value: 'chunks[2].body.as<switch_manual_int_size_else::chunk::dummy>.rest'
		is: '[0x10, 0x20, 0x30, 0x40, 0x50, 0x60, 0x70, 0x80]'.
	self value: 'chunks[3].code' is: '255'.
	self value: 'chunks[3].body.as<switch_manual_int_size_else::chunk::dummy>.rest' is: '[].as<bytes>'
]

{ #category : 'tests' }
KSOfficialTest >> testSwitchManualIntSizeEos [

	self read: 'switch_manual_int_size_eos' from: 'switch_tlv.bin'.
	self value: 'chunks.size' is: '4'.
	self value: 'chunks[0].code' is: '17'.
	self value: 'chunks[0].body.body.as<switch_manual_int_size_eos::chunk_body::chunk_meta>.title' is: '"Stuff"'.
	self value: 'chunks[0].body.body.as<switch_manual_int_size_eos::chunk_body::chunk_meta>.author' is: '"Me"'.
	self value: 'chunks[1].code' is: '34'.
	self
		value: 'chunks[1].body.body.as<switch_manual_int_size_eos::chunk_body::chunk_dir>.entries'
		is: '[''AAAA'', ''BBBB'', ''CCCC'']'.
	self value: 'chunks[2].code' is: '51'.
	self value: 'chunks[2].body.body.as<bytes>' is: '[0x10, 0x20, 0x30, 0x40, 0x50, 0x60, 0x70, 0x80].as<bytes>'.
	self value: 'chunks[3].code' is: '255'.
	self value: 'chunks[3].body.body.as<bytes>' is: '[].as<bytes>'
]

{ #category : 'tests' }
KSOfficialTest >> testSwitchManualStr [

	self read: 'switch_manual_str' from: 'switch_opcodes.bin'.
	self value: 'opcodes.size' is: '4'.
	self value: 'opcodes[0].code' is: '"S"'.
	self value: 'opcodes[0].body.as<switch_manual_str::opcode::strval>.value' is: '"foobar"'.
	self value: 'opcodes[1].code' is: '"I"'.
	self value: 'opcodes[1].body.as<switch_manual_str::opcode::intval>.value' is: '66'.
	self value: 'opcodes[2].code' is: '"I"'.
	self value: 'opcodes[2].body.as<switch_manual_str::opcode::intval>.value' is: '55'.
	self value: 'opcodes[3].code' is: '"S"'.
	self value: 'opcodes[3].body.as<switch_manual_str::opcode::strval>.value' is: '""'
]

{ #category : 'tests' }
KSOfficialTest >> testSwitchManualStrElse [

	self read: 'switch_manual_str_else' from: 'switch_opcodes2.bin'.
	self value: 'opcodes.size' is: '4'.
	self value: 'opcodes[0].code' is: '"S"'.
	self value: 'opcodes[0].body.as<switch_manual_str_else::opcode::strval>.value' is: '"foo"'.
	self value: 'opcodes[1].code' is: '"X"'.
	self value: 'opcodes[1].body.as<switch_manual_str_else::opcode::noneval>.filler' is: '66'.
	self value: 'opcodes[2].code' is: '"Y"'.
	self value: 'opcodes[2].body.as<switch_manual_str_else::opcode::noneval>.filler' is: '51966'.
	self value: 'opcodes[3].code' is: '"I"'.
	self value: 'opcodes[3].body.as<switch_manual_str_else::opcode::intval>.value' is: '7'
]

{ #category : 'tests' }
KSOfficialTest >> testSwitchMultiBoolOps [

	self read: 'switch_multi_bool_ops' from: 'switch_integers.bin'.
	self value: 'opcodes.size' is: '4'.
	self value: 'opcodes[0].code' is: '1'.
	self value: 'opcodes[0].body' is: '7'.
	self value: 'opcodes[1].code' is: '2'.
	self value: 'opcodes[1].body' is: '16448'.
	self value: 'opcodes[2].code' is: '4'.
	self value: 'opcodes[2].body' is: '4919'.
	self value: 'opcodes[3].code' is: '8'.
	self value: 'opcodes[3].body' is: '4919'
]

{ #category : 'tests' }
KSOfficialTest >> testSwitchRepeatExpr [

	self read: 'switch_repeat_expr' from: 'switch_integers.bin'.
	self value: 'codes.size' is: '3'.
	self value: 'codes[0]' is: '1'.
	self value: 'codes[1]' is: '7'.
	self value: 'codes[2]' is: '2'.
	self value: 'body[0].as<switch_repeat_expr::one>.first' is: '[0x40, 0x40, 0x04, 0x37]'.
	self value: 'body[1].as<switch_repeat_expr::two>.second' is: '[0x13, 0x00, 0x00, 0x08]'.
	self value: 'body[2].as<switch_repeat_expr::one>.first' is: '[0x37, 0x13, 0x00, 0x00]'
]

{ #category : 'tests' }
KSOfficialTest >> testSwitchRepeatExprInvalid [

	self read: 'switch_repeat_expr_invalid' from: 'switch_integers.bin'.
	self value: 'codes.size' is: '3'.
	self value: 'codes[0]' is: '1'.
	self value: 'codes[1]' is: '7'.
	self value: 'codes[2]' is: '2'.
	self value: 'body[0].as<switch_repeat_expr_invalid::one>.first' is: '[0x40, 0x40, 0x04, 0x37]'.
	self value: 'body[1].as<bytes>' is: '[0x13, 0x00, 0x00, 0x08]'.
	self value: 'body[2].as<switch_repeat_expr_invalid::two>.second' is: '[0x37, 0x13, 0x00, 0x00]'
]

{ #category : 'tests' }
KSOfficialTest >> testTermBytes [

	self read: 'term_bytes' from: 'term_strz.bin'.
	self value: 's1' is: '[0x66, 0x6f, 0x6f]'.
	self value: 's2' is: '[0x62, 0x61, 0x72]'.
	self value: 's3' is: '[0x7c, 0x62, 0x61, 0x7a, 0x40]'
]

{ #category : 'tests' }
KSOfficialTest >> testTermBytes2 [

	self read: 'term_bytes2' from: 'term_strz.bin'.
	self value: 's1' is: '[0x66, 0x6f, 0x6f]'.
	self value: 's2' is: '[0x62, 0x61, 0x72, 0x7c]'.
	self value: 's3' is: '[0x62, 0x61, 0x7a]'
]

{ #category : 'tests' }
KSOfficialTest >> testTermBytes3 [

	self read: 'term_bytes3' from: 'term_strz.bin'.
	self value: 's1' is: '[0x66, 0x6f, 0x6f]'.
	self value: 's2' is: '[0x7c, 0x62, 0x61, 0x72, 0x7c, 0x62, 0x61, 0x7a]'.
	self value: 's3' is: '[].as<bytes>'
]

{ #category : 'tests' }
KSOfficialTest >> testTermBytes4 [

	self read: 'term_bytes4' from: 'term_strz.bin'.
	self value: 's1.value' is: '[0x66, 0x6f, 0x6f]'.
	self value: 's2.value' is: '[0x62, 0x61, 0x72]'.
	self value: 's3.value' is: '[0x62, 0x61, 0x7a]'
]

{ #category : 'tests' }
KSOfficialTest >> testTermStruct [

	self read: 'term_struct' from: 'term_strz.bin'.
	self value: 's1.value' is: '[0x66, 0x6f, 0x6f]'.
	self value: 's2.value' is: '[0x62, 0x61, 0x72]'.
	self value: 's3.value' is: '[0x7c, 0x62, 0x61, 0x7a, 0x40]'
]

{ #category : 'tests' }
KSOfficialTest >> testTermStruct2 [

	self read: 'term_struct2' from: 'term_strz.bin'.
	self value: 's1.value' is: '[0x66, 0x6f, 0x6f]'.
	self value: 's2.value' is: '[0x62, 0x61, 0x72, 0x7c]'.
	self value: 's3.value' is: '[0x62, 0x61, 0x7a]'
]

{ #category : 'tests' }
KSOfficialTest >> testTermStruct3 [

	self read: 'term_struct3' from: 'term_strz.bin'.
	self value: 's1.value' is: '[0x66, 0x6f, 0x6f]'.
	self value: 's2.value' is: '[0x7c, 0x62, 0x61, 0x72, 0x7c, 0x62, 0x61, 0x7a]'.
	self value: 's3.value' is: '[].as<bytes>'
]

{ #category : 'tests' }
KSOfficialTest >> testTermStruct4 [

	self read: 'term_struct4' from: 'term_strz.bin'.
	self value: 's1.value.value' is: '[0x66, 0x6f, 0x6f]'.
	self value: 's2.value.value' is: '[0x62, 0x61, 0x72]'.
	self value: 's3.value.value' is: '[0x62, 0x61, 0x7a]'
]

{ #category : 'tests' }
KSOfficialTest >> testTermStrz [

	self read: 'term_strz' from: 'term_strz.bin'.
	self value: 's1' is: '"foo"'.
	self value: 's2' is: '"bar"'.
	self value: 's3' is: '"|baz@"'
]

{ #category : 'tests' }
KSOfficialTest >> testTermStrz2 [

	self read: 'term_strz2' from: 'term_strz.bin'.
	self value: 's1' is: '"foo"'.
	self value: 's2' is: '"bar|"'.
	self value: 's3' is: '"baz"'
]

{ #category : 'tests' }
KSOfficialTest >> testTermStrz3 [

	self read: 'term_strz3' from: 'term_strz.bin'.
	self value: 's1' is: '"foo"'.
	self value: 's2' is: '"|bar|baz"'.
	self value: 's3' is: '""'
]

{ #category : 'tests' }
KSOfficialTest >> testTermStrz4 [

	self read: 'term_strz4' from: 'term_strz.bin'.
	self value: 's1.value' is: '"foo"'.
	self value: 's2.value' is: '"bar"'.
	self value: 's3.value' is: '"baz"'
]

{ #category : 'tests' }
KSOfficialTest >> testTermStrzUtf16V1 [

	self read: 'term_strz_utf16_v1' from: 'term_strz_utf16.bin'.
	self value: 's1' is: '"aȀb"'.
	self value: 's2' is: '"cȀd"'.
	self value: 'term' is: '0'.
	self value: 's3' is: '"eȀf\u0000"'
]

{ #category : 'tests' }
KSOfficialTest >> testTermStrzUtf16V2 [

	self read: 'term_strz_utf16_v2' from: 'term_strz_utf16.bin'.
	self value: 's1' is: '"aȀb"'.
	self value: 's2' is: '"cȀd\u0000"'.
	self value: 's3' is: '"eȀf"'
]

{ #category : 'tests' }
KSOfficialTest >> testTermStrzUtf16V3 [

	self read: 'term_strz_utf16_v3' from: 'term_strz_utf16.bin'.
	self value: 's1' is: '"aȀb"'.
	self value: 'term' is: '0'.
	self value: 's2' is: '"cȀd"'.
	self value: 's3' is: '""'
]

{ #category : 'tests' }
KSOfficialTest >> testTermStrzUtf16V4 [

	self read: 'term_strz_utf16_v4' from: 'term_strz_utf16.bin'.
	self value: 's1.value' is: '"aȀb"'.
	self value: 's2.value' is: '"cȀd"'.
	self value: 's3.value' is: '"eȀf"'
]

{ #category : 'tests' }
KSOfficialTest >> testTermU1Val [

	self read: 'term_u1_val' from: 'str_encodings.bin'.
	self value: 'foo' is: '[
  0x0a, 0x00, 0x53, 0x6f, 0x6d, 0x65, 0x20, 0x41,
  0x53, 0x43, 0x49, 0x49, 0x0f, 0x00
]'.
	self value: 'bar' is: '"こんに"'
]

{ #category : 'tests' }
KSOfficialTest >> testToStringCustom [

	self load: 'to_string_custom'
]

{ #category : 'tests' }
KSOfficialTest >> testTsPacketHeader [

	self read: 'ts_packet_header' from: 'ts_packet.bin'.
	self value: 'sync_byte' is: '71'.
	self value: 'transport_error_indicator' is: 'false'.
	self value: 'payload_unit_start_indicator' is: 'false'.
	self value: 'transport_priority' is: 'true'.
	self value: 'pid' is: '33'.
	self value: 'transport_scrambling_control' is: '0'.
	self value: 'adaptation_field_control' is: 'ts_packet_header::adaptation_field_control_enum::payload_only'
]

{ #category : 'tests' }
KSOfficialTest >> testTypeIntUnaryOp [

	self read: 'type_int_unary_op' from: 'fixed_struct.bin'.
	self value: 'value_s2' is: '16720'.
	self value: 'value_s8' is: '4706543082108963651'.
	self value: 'unary_s2' is: '-16720'.
	self value: 'unary_s8' is: '-4706543082108963651'
]

{ #category : 'tests' }
KSOfficialTest >> testTypeTernary [

	self read: 'type_ternary' from: 'term_strz.bin'.
	self value: 'dif.value' is: '101'
]

{ #category : 'tests' }
KSOfficialTest >> testTypeTernary2ndFalsy [

	self read: 'type_ternary_2nd_falsy' from: 'switch_integers.bin'.
	self value: 'v_false' is: 'false'.
	self value: 'v_int_zero' is: '0'.
	self value: 'v_int_neg_zero' is: '-0'.
	self value: 'v_float_zero' is: '0.0'.
	self value: 'v_float_neg_zero' is: '-0.0'.
	self value: 'v_str_w_zero' is: '"0"'.
	self value: 'v_str_w_zero.length' is: '1'.
	self value: 'ut.m' is: '7'.
	self value: 'v_null_ut' is: 'null'.
	self value: 'v_str_empty' is: '""'.
	self value: 'v_str_empty.length' is: '0'.
	self value: 'int_array.size' is: '2'.
	self value: 'v_int_array_empty.size' is: '0'
]

{ #category : 'tests' }
KSOfficialTest >> testTypeTernaryOpaque [

	self read: 'type_ternary_opaque' from: 'term_strz.bin'.
	self value: 'dif.one.as<u1>' is: '102'
]

{ #category : 'tests' }
KSOfficialTest >> testUserType [

	self read: 'user_type' from: 'repeat_until_s4.bin'.
	self value: 'one.width' is: '66'.
	self value: 'one.height' is: '4919'
]

{ #category : 'tests' }
KSOfficialTest >> testValidEqStrEncodings [

	self read: 'valid_eq_str_encodings' from: 'str_encodings.bin'
]

{ #category : 'tests' }
KSOfficialTest >> testValidFailAnyofInt [

	self read: 'valid_fail_anyof_int' from: 'fixed_struct.bin' failsWith: KSValidationNotAnyOfError
]

{ #category : 'tests' }
KSOfficialTest >> testValidFailContents [

	self read: 'valid_fail_contents' from: 'fixed_struct.bin' failsWith: KSValidationNotEqualError
]

{ #category : 'tests' }
KSOfficialTest >> testValidFailContentsInst [

	self read: 'valid_fail_contents_inst' from: 'fixed_struct.bin' failsWith: KSValidationNotEqualError
]

{ #category : 'tests' }
KSOfficialTest >> testValidFailEqBytes [

	self read: 'valid_fail_eq_bytes' from: 'fixed_struct.bin' failsWith: KSValidationNotEqualError
]

{ #category : 'tests' }
KSOfficialTest >> testValidFailEqInt [

	self read: 'valid_fail_eq_int' from: 'fixed_struct.bin' failsWith: KSValidationNotEqualError
]

{ #category : 'tests' }
KSOfficialTest >> testValidFailEqStr [

	self read: 'valid_fail_eq_str' from: 'fixed_struct.bin' failsWith: KSValidationNotEqualError
]

{ #category : 'tests' }
KSOfficialTest >> testValidFailExpr [

	self read: 'valid_fail_expr' from: 'nav_parent_switch.bin' failsWith: KSValidationExpressionError
]

{ #category : 'tests' }
KSOfficialTest >> testValidFailInEnum [

	self read: 'valid_fail_in_enum' from: 'enum_0.bin' failsWith: KSValidationNotInEnumError
]

{ #category : 'tests' }
KSOfficialTest >> testValidFailInst [

	self read: 'valid_fail_inst' from: 'fixed_struct.bin' failsWith: KSValidationNotEqualError
]

{ #category : 'tests' }
KSOfficialTest >> testValidFailMaxInt [

	self read: 'valid_fail_max_int' from: 'fixed_struct.bin' failsWith: KSValidationGreaterThanError
]

{ #category : 'tests' }
KSOfficialTest >> testValidFailMinInt [

	self read: 'valid_fail_min_int' from: 'fixed_struct.bin' failsWith: KSValidationLessThanError
]

{ #category : 'tests' }
KSOfficialTest >> testValidFailRangeBytes [

	self read: 'valid_fail_range_bytes' from: 'fixed_struct.bin' failsWith: KSValidationGreaterThanError
]

{ #category : 'tests' }
KSOfficialTest >> testValidFailRangeFloat [

	self read: 'valid_fail_range_float' from: 'floating_points.bin' failsWith: KSValidationGreaterThanError
]

{ #category : 'tests' }
KSOfficialTest >> testValidFailRangeInt [

	self read: 'valid_fail_range_int' from: 'fixed_struct.bin' failsWith: KSValidationGreaterThanError
]

{ #category : 'tests' }
KSOfficialTest >> testValidFailRangeStr [

	self read: 'valid_fail_range_str' from: 'fixed_struct.bin' failsWith: KSValidationGreaterThanError
]

{ #category : 'tests' }
KSOfficialTest >> testValidFailRepeatAnyofInt [

	self read: 'valid_fail_repeat_anyof_int' from: 'process_coerce_bytes.bin' failsWith: KSValidationNotAnyOfError
]

{ #category : 'tests' }
KSOfficialTest >> testValidFailRepeatContents [

	self read: 'valid_fail_repeat_contents' from: 'bcd_user_type_be.bin' failsWith: KSValidationNotEqualError
]

{ #category : 'tests' }
KSOfficialTest >> testValidFailRepeatEqInt [

	self read: 'valid_fail_repeat_eq_int' from: 'bcd_user_type_be.bin' failsWith: KSValidationNotEqualError
]

{ #category : 'tests' }
KSOfficialTest >> testValidFailRepeatExpr [

	self read: 'valid_fail_repeat_expr' from: 'bcd_user_type_be.bin' failsWith: KSValidationExpressionError
]

{ #category : 'tests' }
KSOfficialTest >> testValidFailRepeatInst [

	self read: 'valid_fail_repeat_inst' from: 'bcd_user_type_be.bin' failsWith: KSValidationNotEqualError
]

{ #category : 'tests' }
KSOfficialTest >> testValidFailRepeatMaxInt [

	self read: 'valid_fail_repeat_max_int' from: 'nav_parent_switch.bin' failsWith: KSValidationGreaterThanError
]

{ #category : 'tests' }
KSOfficialTest >> testValidFailRepeatMinInt [

	self read: 'valid_fail_repeat_min_int' from: 'process_coerce_bytes.bin' failsWith: KSValidationLessThanError
]

{ #category : 'tests' }
KSOfficialTest >> testValidLong [

	self read: 'valid_long' from: 'fixed_struct.bin'
]

{ #category : 'tests' }
KSOfficialTest >> testValidNotParsedIf [

	self read: 'valid_not_parsed_if' from: 'fixed_struct.bin'
]

{ #category : 'tests' }
KSOfficialTest >> testValidOptionalId [

	self read: 'valid_optional_id' from: 'fixed_struct.bin'
]

{ #category : 'tests' }
KSOfficialTest >> testValidShort [

	self read: 'valid_short' from: 'fixed_struct.bin'
]

{ #category : 'tests' }
KSOfficialTest >> testValidSwitch [

	self read: 'valid_switch' from: 'fixed_struct.bin'
]

{ #category : 'tests' }
KSOfficialTest >> testYamlInts [

	self read: 'yaml_ints' from: 'fixed_struct.bin'.
	self value: 'test_u4_dec' is: '0xffffffff'.
	self value: 'test_u4_hex' is: '0xffffffff'.
	self value: 'test_u8_dec' is: '0xffffffffffffffff'.
	self value: 'test_u8_hex' is: '0xffffffffffffffff'
]

{ #category : 'tests' }
KSOfficialTest >> testZlibSurrounded [

	self read: 'zlib_surrounded' from: 'zlib_surrounded.bin'.
	self value: 'zlib.num' is: '-1'
]

{ #category : 'tests' }
KSOfficialTest >> testZlibWithHeader78 [

	self read: 'zlib_with_header_78' from: 'zlib_with_header_78.bin'.
	self value: 'data' is: '[0x61, 0x20, 0x71, 0x75, 0x69, 0x63, 0x6b, 0x20,
 0x62, 0x72, 0x6f, 0x77, 0x6e, 0x20, 0x66, 0x6f,
 0x78, 0x20, 0x6a, 0x75, 0x6d, 0x70, 0x73, 0x20,
 0x6f, 0x76, 0x65, 0x72]'
]
