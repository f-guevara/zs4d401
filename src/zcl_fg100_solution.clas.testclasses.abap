CLASS ltcl_find_flights DEFINITION FINAL FOR TESTING
  RISK LEVEL HARMLESS
  DURATION MEDIUM.

  PRIVATE SECTION.
    METHODS test_find_cargo_flight FOR TESTING.

ENDCLASS.

CLASS ltcl_find_flights IMPLEMENTATION.

  METHOD test_find_cargo_flight.

  " Step 1 - Read one cargo flight from DB
  SELECT SINGLE carrier_id, connection_id, flight_date,
                airport_from_id, airport_to_id
    FROM /lrn/cargoflight
    INTO @DATA(some_flight_data).

  " Step 2 - If no data, fail the test
  IF sy-subrc <> 0.
    cl_abap_unit_assert=>fail( msg = 'No cargo flights in DB' ).
    RETURN.
  ENDIF.

  " Step 3 - Create carrier instance
  DATA carrier TYPE REF TO lcl_carrier.
  TRY.
    carrier = lcl_carrier=>get_instance( i_carrier_id = some_flight_data-carrier_id ).
  CATCH cx_root INTO DATA(exc_root).
  cl_abap_unit_assert=>fail( exc_root->get_text( ) ).
    RETURN.
  ENDTRY.

  " Step 4 - Call find_cargo_flight
  DATA flight     TYPE REF TO lcl_flight.
  DATA days_later TYPE i.

  carrier->find_cargo_flight(
    EXPORTING
      i_airport_from_id = some_flight_data-airport_from_id
      i_airport_to_id   = some_flight_data-airport_to_id
      i_from_date       = some_flight_data-flight_date
      i_cargo           = 1
    IMPORTING
      e_flight          = flight
      e_days_later      = days_later ).

  " Step 5 - Assert results
  cl_abap_unit_assert=>assert_bound(
    act = flight
    msg = 'No flight object returned' ).

  cl_abap_unit_assert=>assert_equals(
    act = days_later
    exp = 0
    msg = 'days_later should be 0' ).

ENDMETHOD.

ENDCLASS.
