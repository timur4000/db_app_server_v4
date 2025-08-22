CREATE FUNCTION fx.example_collection_of_collections() RETURNS text
    LANGUAGE plpgsql
    AS $$

BEGIN

RETURN
'"Data": [
    {
      "IdRow": 91,
      "IdGroup": 87,
      "NumberOfRecords": 2,
      "ErrorCode": 0,
      "CodeGroup": "user",
      "TypeGroup": "user",
      "NameGroup": "List of users",
      "Message": "",
      "Note": "",
      "Comment": "",
      "Items": [
        {
          "IdUser": 123,
          "NameUser": "Michael Wilson"
        },
        {
          "IdUser": 788,
          "NameUser": "Joseph Carpenter"
        }
      ]
    },
    {
      "IdRow": 92,
      "IdGroup": 88,
      "NumberOfRecords": 3,
      "ErrorCode": 0,
      "CodeGroup": "item",
      "TypeGroup": "item",
      "NameGroup": "List of items",
      "Message": "",
      "Note": "",
      "Comment": "",
      "Items": [
        {
          "IdItem": 7081,
          "NameItem": "Table",
          "Color": "Yellow"
        },
        {
          "IdItem": 7082,
          "NameItem": "Chair",
          "Color": "Brown"
        },
        {
          "IdItem": 7083,
          "NameItem": "Lamp",
          "Color": "Dark green"
        }
      ]
    }
  ]'::TEXT;
END;
$$;